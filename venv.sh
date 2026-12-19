#!/usr/bin/env bash
# Manage this project's Python virtual environment (.venv next to this script).
#
# Usage (works in bash and zsh):
#   source venv.sh create       # create .venv, install requirements.txt, then activate
#   source venv.sh activate     # activate .venv in the current shell
#   source venv.sh deactivate   # deactivate the active virtual environment
#   ./venv.sh create            # create + install only
#   ./venv.sh sync              # install what requirements.txt adds, uninstall what it drops
#   ./venv.sh activate          # open a new shell with .venv active (make activate)
#   ./venv.sh deactivate        # run in that shell: close it (make deactivate)
#
# A script run as a child process cannot change the environment of the shell
# that started it, so run that way, 'activate' opens a new shell (your zsh or
# bash, with your usual config) instead, and 'deactivate' closes it. That shell
# syncs .venv at the next prompt whenever requirements.txt changes.
#
# Pick a different interpreter with PYTHON, e.g.:
#   PYTHON=python3.12 source venv.sh create

# Where this file lives and whether it was sourced. Determined at top level:
# inside a function these report the function, not the file.
if [ -n "${ZSH_VERSION:-}" ]; then
    eval '_venv_script="${(%):-%x}"'   # eval: bash cannot parse this zsh syntax
    case "${ZSH_EVAL_CONTEXT:-}" in
        *:file*) _venv_sourced=1 ;;
        *)       _venv_sourced=0 ;;
    esac
elif [ -n "${BASH_VERSION:-}" ]; then
    _venv_script="${BASH_SOURCE[0]}"
    if [ "${BASH_SOURCE[0]}" != "$0" ]; then _venv_sourced=1; else _venv_sourced=0; fi
else
    echo "venv.sh: run it with bash or zsh" >&2
    return 1 2>/dev/null || exit 1
fi
_venv_root="$(cd "$(dirname "$_venv_script")" && pwd)"

# 'activate' run as a program: start a new interactive shell that reads the
# user's usual startup files and then activates .venv, so .venv/bin is first in
# PATH. 'deactivate' run as a program inside it creates $VENV_SH_SHELL/exit; a
# prompt hook sees the file once that command returns, and exits the shell.
_venv_shell() {
    local _v_dir="$1" _v_tmp _v_base="${TMPDIR:-/tmp}"

    if [ -n "${VENV_SH_SHELL:-}" ] && [ "${VIRTUAL_ENV:-}" = "$_v_dir" ]; then
        echo "Already in the shell opened by 'make activate'. Leave it with: make deactivate"
        return 0
    fi

    _v_tmp="$(mktemp -d "${_v_base%/}/venv-sh.XXXXXX")" || return 1

    # Read last by both zsh and bash. It must print nothing: output while zsh
    # starts up breaks Powerlevel10k's instant prompt.
    cat > "$_v_tmp/rc" <<'EOF'
. "$_VENV_SH_VENV/bin/activate"
_venv_sh_dir="$_VENV_SH_VENV"
unset _VENV_SH_VENV
# Before each prompt: exit if 'venv.sh deactivate' asked to, and sync .venv if
# requirements.txt changed since the last sync (or since the last failed try).
# Keeps $? for the prompt.
_venv_sh_precmd() {
    local _rc=$? _req="${_venv_sh_dir%/*}/requirements.txt"
    local _stamp="$_venv_sh_dir/.installed" _failed="$VENV_SH_SHELL/sync-failed"
    if [ -e "$VENV_SH_SHELL/exit" ]; then exit 0; fi
    if [ -f "$_req" ] && { [ ! -e "$_stamp" ] || [ "$_req" -nt "$_stamp" ]; } &&
        { [ ! -e "$_failed" ] || [ "$_req" -nt "$_failed" ]; }; then
        echo "requirements.txt changed: syncing .venv"
        if command bash "${_venv_sh_dir%/*}/venv.sh" sync; then
            command rm -f "$_failed"
        else
            command touch "$_failed"
            echo "Could not sync .venv. Fix requirements.txt and save it to try again."
        fi
    fi
    return $_rc
}
if [ -n "${ZSH_VERSION:-}" ]; then
    precmd_functions+=(_venv_sh_precmd)
else
    PROMPT_COMMAND="_venv_sh_precmd${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
EOF

    # The new shell must not look like a sub-make to the make commands run in it.
    unset MAKELEVEL MAKEFLAGS MFLAGS

    echo "Opening a new shell with $_v_dir active ($("$_v_dir/bin/python" --version 2>&1))."
    echo "Changes to requirements.txt are applied at the next prompt."
    echo "Leave it with: make deactivate (or exit)"

    case "${SHELL##*/}" in
        zsh)
            # zsh has no --rcfile: point ZDOTDIR here, and have these files load
            # the user's own from where zsh would have found them.
            cat > "$_v_tmp/.zshenv" <<'EOF'
ZDOTDIR="$_VENV_SH_ZDOTDIR"
[ -f "$ZDOTDIR/.zshenv" ] && . "$ZDOTDIR/.zshenv"
_VENV_SH_ZDOTDIR="$ZDOTDIR"   # the user's .zshenv may have changed it
ZDOTDIR="$VENV_SH_SHELL"      # so that zsh reads .zshrc from here too
EOF
            cat > "$_v_tmp/.zshrc" <<'EOF'
ZDOTDIR="$_VENV_SH_ZDOTDIR"
unset _VENV_SH_ZDOTDIR
# /etc/zshrc set HISTFILE from ZDOTDIR while ZDOTDIR pointed to this folder.
if [ "${HISTFILE:-}" = "$VENV_SH_SHELL/.zsh_history" ]; then
    HISTFILE="$ZDOTDIR/.zsh_history"
fi
[ -f "$ZDOTDIR/.zshrc" ] && . "$ZDOTDIR/.zshrc"
. "$VENV_SH_SHELL/rc"
EOF
            VENV_SH_SHELL="$_v_tmp" _VENV_SH_VENV="$_v_dir" \
                _VENV_SH_ZDOTDIR="${ZDOTDIR:-$HOME}" ZDOTDIR="$_v_tmp" "$SHELL" -i
            ;;
        *)
            cat > "$_v_tmp/bashrc" <<'EOF'
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
. "$VENV_SH_SHELL/rc"
EOF
            VENV_SH_SHELL="$_v_tmp" _VENV_SH_VENV="$_v_dir" \
                bash --rcfile "$_v_tmp/bashrc" -i
            ;;
    esac

    rm -rf "$_v_tmp"
    echo "Left the .venv shell."
}

_venv_main() {
    # Names are prefixed so they cannot clash with variables set by bin/activate.
    local _v_cmd="${1:-help}"
    local _v_dir="$_venv_root/.venv"
    local _v_python="${PYTHON:-python3}"

    case "$_v_cmd" in
        create)
            if [ -d "$_v_dir" ]; then
                echo "Virtual environment already exists: $_v_dir"
            else
                if ! command -v "$_v_python" >/dev/null 2>&1; then
                    echo "error: '$_v_python' not found" >&2
                    return 1
                fi
                echo "Creating virtual environment with $("$_v_python" --version 2>&1) at $_v_dir"
                "$_v_python" -m venv "$_v_dir" || return 1
                "$_v_dir/bin/python" -m pip install --upgrade pip || return 1
            fi
            _venv_main sync || return 1
            if [ "$_venv_sourced" = 1 ]; then
                _venv_main activate
            else
                echo "Done. Activate it with: make activate (or source venv.sh activate)"
            fi
            ;;

        sync)
            # .venv/.installed is a copy of requirements.txt as of the last sync.
            # Its mtime is when that copy was taken, before installing: make, and
            # the 'make activate' shell, sync again once requirements.txt is newer.
            local _v_req="$_venv_root/requirements.txt" _v_stamp="$_v_dir/.installed"
            if [ ! -x "$_v_dir/bin/python" ]; then
                echo "error: no virtual environment at $_v_dir" >&2
                echo "Create it first: make create (or source venv.sh create)" >&2
                return 1
            fi
            rm -f "$_v_stamp.new"
            if [ -f "$_v_req" ]; then
                cp "$_v_req" "$_v_stamp.new" || return 1
            else
                touch "$_v_stamp.new" || return 1
            fi
            # Uninstall the packages that were in it last time and are not now,
            # unless a package that stays installed depends on them.
            "$_v_dir/bin/python" -I - "$_v_stamp" "$_v_stamp.new" <<'EOF' || { rm -f "$_v_stamp.new"; return 1; }
import re, subprocess, sys
from importlib.metadata import distributions

def norm(name):
    return re.sub(r"[-_.]+", "-", name).lower()

def name_of(spec):
    m = re.match(r"\s*([A-Za-z0-9][A-Za-z0-9._-]*)", spec)
    return norm(m.group(1)) if m else None

def listed(path):
    try:
        with open(path) as f:
            lines = f.read().splitlines()
    except OSError:
        return set()
    return {name_of(line) for line in lines
            if line.strip() and not line.lstrip().startswith(("#", "-"))} - {None}

installed = {norm(d.name or ""): d for d in distributions()}
removed = (listed(sys.argv[1]) - listed(sys.argv[2])) & installed.keys()
needed = {name_of(req) for name, dist in installed.items() if name not in removed
          for req in dist.requires or [] if not re.search(r"\bextra\s*==", req)}
for name in sorted(removed & needed):
    print(f"Keeping {name}: removed from requirements.txt, but another package needs it", flush=True)
gone = sorted(removed - needed)
if gone:
    print("Uninstalling, removed from requirements.txt:", " ".join(gone), flush=True)
    sys.exit(subprocess.call([sys.executable, "-m", "pip", "uninstall", "-y", *gone]))
EOF
            if [ -f "$_v_req" ]; then
                echo "Installing packages from requirements.txt"
                "$_v_dir/bin/python" -m pip install -r "$_v_req" || { rm -f "$_v_stamp.new"; return 1; }
            fi
            mv -f "$_v_stamp.new" "$_v_stamp"
            ;;

        activate)
            if [ ! -f "$_v_dir/bin/activate" ]; then
                echo "error: no virtual environment at $_v_dir" >&2
                echo "Create it first: make create (or source venv.sh create)" >&2
                return 1
            fi
            if [ "$_venv_sourced" = 1 ]; then
                . "$_v_dir/bin/activate" || return 1
                echo "Activated $VIRTUAL_ENV ($(python --version 2>&1))"
            else
                _venv_shell "$_v_dir"
            fi
            ;;

        deactivate)
            if [ "$_venv_sourced" = 1 ]; then
                if [ -z "${VIRTUAL_ENV:-}" ] || ! command -v deactivate >/dev/null 2>&1; then
                    echo "No virtual environment is active."
                    return 0
                fi
                deactivate
                echo "Deactivated."
            elif [ -n "${VENV_SH_SHELL:-}" ] && [ -d "$VENV_SH_SHELL" ]; then
                # In the shell opened by 'activate': it exits when this returns.
                touch "$VENV_SH_SHELL/exit" || return 1
            elif [ -n "${VIRTUAL_ENV:-}" ]; then
                echo "error: $VIRTUAL_ENV was activated in this shell itself, not by 'make activate'," >&2
                echo "and make cannot change this shell. Deactivate it with: deactivate" >&2
                return 1
            else
                echo "No virtual environment is active."
            fi
            ;;

        help|-h|--help)
            sed -n '2,/^$/p' "$_venv_script" | sed 's/^# \{0,1\}//'
            ;;

        *)
            echo "error: unknown command '$_v_cmd' (use create, sync, activate, deactivate or help)" >&2
            return 1
            ;;
    esac
}

if _venv_main "$@"; then _venv_rc=0; else _venv_rc=1; fi
unset -f _venv_main _venv_shell
unset _venv_script _venv_root _venv_sourced
if [ "$_venv_rc" = 0 ]; then
    unset _venv_rc
    return 0 2>/dev/null || exit 0
else
    unset _venv_rc
    return 1 2>/dev/null || exit 1
fi
