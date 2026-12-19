# Python AI Hackathon

## Setting up the environment with `make`

The project uses a Python virtual environment in `.venv`, with the packages
listed in `requirements.txt`. The `Makefile` creates and manages it for you.

You need `make`, `python3` and bash or zsh (macOS or Linux).

### Quick start

```sh
make activate     # creates .venv on first run, then opens a shell with it active
# ... work: python, pytest, jupyter ...
make deactivate   # or `exit`: returns to your original shell
```

### Commands

Run `make` with no target to print this list.

| Command           | What it does                                                                 |
| ----------------- | ---------------------------------------------------------------------------- |
| `make help`       | Show the available commands (the default when you run `make`).              |
| `make create`     | Create `.venv` and sync it with `requirements.txt` when that file changes.   |
| `make activate`   | Open a new shell with `.venv` active. Runs `make create` first if needed.    |
| `make deactivate` | Leave the shell opened by `make activate`.                                   |
| `make clean`      | Delete `.venv`. Deactivate it first if it is active.                         |

### Why `make activate` opens a new shell

`make` cannot change the shell you run it from, so `make activate` starts a new
shell (your zsh or bash, with your usual config) that has `.venv` active. Run
`make deactivate` or `exit` inside it to go back to the shell you started from.

### Adding or removing a package

Edit `requirements.txt` and save it. `.venv` follows it: packages you add are
installed, and packages you delete are uninstalled (unless another installed
package still needs them; their own dependencies stay installed).

- In the shell opened by `make activate`, this happens by itself at the next
  prompt: press Enter or run any command.
- Anywhere else, run `make create`. It does nothing if `requirements.txt` has
  not changed since the last sync.

### Using a different Python version

```sh
make create PYTHON=python3.12
```

`PYTHON` is only used when `.venv` is created. To switch an existing
environment to another version, recreate it:

```sh
make deactivate   # if you are in the .venv shell
make clean
make create PYTHON=python3.12
```

### Without `make`

`venv.sh` does the work behind the `Makefile`. Sourced, it activates `.venv` in
your current shell instead of opening a new one:

```sh
source venv.sh create       # create .venv, install requirements.txt, activate it
source venv.sh activate     # activate .venv in the current shell
deactivate                  # deactivate it
```
