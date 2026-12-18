#!/usr/bin/env bash
# Manage this project's Python virtual environment (.venv next to this script).
#
# Usage (works in bash and zsh):
#   source venv.sh create       # create .venv, install requirements.txt, then activate
#   source venv.sh activate     # activate .venv in the current shell
#   source venv.sh deactivate   # deactivate the active virtual environment
#   ./venv.sh create            # create + install only (an executed script cannot activate)
#
# 'activate' and 'deactivate' must be sourced: a script run as a child process
# cannot change the environment of the shell that started it.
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
            if [ -f "$_venv_root/requirements.txt" ]; then
                echo "Installing packages from requirements.txt"
                "$_v_dir/bin/python" -m pip install -r "$_venv_root/requirements.txt" || return 1
            fi
            if [ "$_venv_sourced" = 1 ]; then
                _venv_main activate
            else
                echo "Done. Activate it with: source venv.sh activate"
            fi
            ;;

        activate)
            if [ "$_venv_sourced" != 1 ]; then
                echo "error: 'activate' must be sourced: source venv.sh activate" >&2
                return 1
            fi
            if [ ! -f "$_v_dir/bin/activate" ]; then
                echo "error: no virtual environment at $_v_dir" >&2
                echo "Create it first: source venv.sh create" >&2
                return 1
            fi
            . "$_v_dir/bin/activate" || return 1
            echo "Activated $VIRTUAL_ENV ($(python --version 2>&1))"
            ;;

        deactivate)
            if [ "$_venv_sourced" != 1 ]; then
                echo "error: 'deactivate' must be sourced: source venv.sh deactivate" >&2
                return 1
            fi
            if [ -z "${VIRTUAL_ENV:-}" ] || ! command -v deactivate >/dev/null 2>&1; then
                echo "No virtual environment is active."
                return 0
            fi
            deactivate
            echo "Deactivated."
            ;;

        help|-h|--help)
            sed -n '2,15p' "$_venv_script" | sed 's/^# \{0,1\}//'
            ;;

        *)
            echo "error: unknown command '$_v_cmd' (use create, activate, deactivate or help)" >&2
            return 1
            ;;
    esac
}

if _venv_main "$@"; then _venv_rc=0; else _venv_rc=1; fi
unset -f _venv_main
unset _venv_script _venv_root _venv_sourced
if [ "$_venv_rc" = 0 ]; then
    unset _venv_rc
    return 0 2>/dev/null || exit 0
else
    unset _venv_rc
    return 1 2>/dev/null || exit 1
fi
