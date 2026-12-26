# dev-env

Sets up my terminal development environment on **Ubuntu**, **WSL Ubuntu** and
**macOS**.

## Usage

```bash
git clone https://github.com/gnantel/dev-env.git ~/dev-env
~/dev-env/install.sh
```

The platform is detected automatically. Re-running is safe: only what is
missing gets installed.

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

## How it is organised

Each component is a folder in `components/` with an `install.sh`, an
`update.sh` or both, run by the main script of the same name. To add one, create
its folder and add its name to `components.sh`, which lists what each platform
gets.

The install scripts must run on bash 3.2, the version macOS ships.

## Tests

```bash
tests/run.sh
```

The tests simulate each platform and install nothing. CI also runs the real
install on Ubuntu and macOS.
