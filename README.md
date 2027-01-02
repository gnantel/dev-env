# dev-env

Sets up my terminal development environment on **Ubuntu**, **WSL Ubuntu** and
**macOS**.

## Usage

```bash
git clone https://github.com/gnantel/dev-env.git ~/dev-env
~/dev-env/install.sh
```

The platform is detected automatically. Re-running is safe: only what is
missing gets installed. If you move the checkout, run `install.sh` again.

On a new Mac, the first `git` command offers to install the Xcode Command Line
Tools; accept, then clone.

To install only some of the tools, name their components:

```bash
~/dev-env/install.sh cli-tools
```

To update the installed tools, including everything else managed by apt or
Homebrew:

```bash
~/dev-env/update.sh
```

## What you get

| Component | Ubuntu | WSL | macOS |
|---|---|---|---|
| Package manager | apt | apt | Homebrew |
| Common utilities (curl, jq, tree, wget and similar) | ✓ | ✓ | ✓ |
| Git with my defaults | ✓ | ✓ | ✓ |
| GitHub CLI | ✓ | ✓ | ✓ |
| tmux, with sessions restored after a restart | ✓ | ✓ | ✓ |
| `~/.local/bin` on the PATH | ✓ | ✓ | ✓ |
| Coloured `ls` | ✓ | ✓ | ✓ |
| Prompt with directory and Git branch | ✓ | ✓ | ✓ |
| Separate command history per tmux pane | ✓ | ✓ | ✓ |
| GNOME Keyring, unlocked from the first shell | | ✓ | |
| Links open in the Windows browser | | ✓ | |

Shell integration works in bash and zsh; your login shell is used.

Git asks for your name and email if they aren't set. They are never stored in
this repository.

If you aren't logged in to GitHub, the install starts the login in your browser.
Git then uses that login.

### Optional components

These are installed only by name, for example `~/dev-env/install.sh ssh-keychain`:

| Component | What it does |
|---|---|
| `copilot-cli` | GitHub Copilot CLI |
| `docker` | Docker Engine with Docker Compose, without `sudo`, on Ubuntu and WSL. This gives your user root-level access to the machine, through the `docker` group |
| `ssh-keychain` | Asks for the passphrase of `~/.ssh/id_ed25519` once per reboot, or once ever on macOS |
| `tunnel` | Runs named SSH port forwards in the background: `tunnel start <name> <host> <local_port> [remote_port]`, `tunnel list`, `tunnel stop <name>` |

## How it is organised

Each component is a folder in `components/` with only the files it needs:

| File | Runs |
|---|---|
| `install.sh` | from the main `install.sh` |
| `update.sh` | from the main `update.sh` |
| `shell.sh` | in every interactive shell |
| `shell.bash`, `shell.zsh` | in that shell only |
| `tests.sh` | from `tests/run.sh` |

To add a component, create its folder and add its name to `components.sh`,
which lists what each platform gets and what is optional.

The install scripts must run on bash 3.2, the version macOS ships.

## Tests

```bash
tests/run.sh
```

The tests simulate each platform and install nothing. CI also runs the real
install on Ubuntu and macOS.
