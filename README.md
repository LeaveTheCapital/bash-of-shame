# Portable zsh aliases and commands

This repository collects shell aliases and configuration notes, with an
installer for the portable aliases in `zsh-aliases.zsh` and the
`fetch-and-status` command.

The aliases in [`zsh-aliases.zsh`](zsh-aliases.zsh) use paths relative to
`$HOME`, so the same file works across machines. To install them into an
existing `.zshrc`, run:

```sh
curl -fsSL https://raw.githubusercontent.com/LeaveTheCapital/bash-of-shame/main/install-zsh-aliases | sh
```

Alternatively, clone this repository and run `./install-zsh-aliases`.

The installer:

- uses and updates the checkout it is run from, or clones the latest repository
  into `~/.local/share/bash-of-shame` when run through the `curl` command;
- adds or replaces one clearly marked alias block in `~/.zshrc`, without
  duplicating aliases on repeated runs (aliases you already define outside the
  managed block are left alone, except `listal`, which is updated); and
- installs `update-zsh-aliases` and `fetch-and-status` in `~/.local/bin` and
  adds that directory to `PATH` for new shells.

Make sure `~/.local/bin` is on your `PATH`, then update from any directory with:

```sh
update-zsh-aliases
```

`update-zsh-aliases` refreshes the aliases and installs both commands.

## Fetch and inspect repositories

`fetch-and-status` needs Git and zsh. It runs `git fetch` followed by
`git status` in each Git checkout directly under `$HOME/code`. Give it a
directory to scan somewhere else. Add `--pull` to pull each checkout after a
successful fetch and before showing its status.

```sh
fetch-and-status
fetch-and-status "$HOME/work repos"
fetch-and-status --pull "$HOME/work repos"
```

The command shows status even when a fetch or pull fails and continues with the
next checkout. It skips pulling a checkout if its fetch fails. It exits with a
nonzero status if any fetch, pull, or status fails.

## Add an alias

To add another shortcut, edit `zsh-aliases.zsh` using this pattern. Submit a
pull request if you are contributing from a fork:

```zsh
alias project-name='cd "$HOME/code/project-name"'
```

Run `update-zsh-aliases` on each machine after changing the file. If you keep
your zsh configuration somewhere other than `$HOME`, the installer respects
`$ZDOTDIR`.

## Contributing

Contributions are welcome through forks and pull requests. You do not need
write access to this repository. See [CONTRIBUTING.md](CONTRIBUTING.md) for the
workflow and checks. This project is licensed under the [MIT License](LICENSE).
Review any shell configuration or dotfile snapshot before sharing it: it may
contain personal information. Generated shell history files are ignored for
new additions, but older copies remain in the repository history.

## Delta support

The installer adds the `deltap` and `deltanp` functions from
[`pret/delta.zsh`](pret/delta.zsh). `deltap <file>` displays a tracked file's
changes with Delta's pager. `deltanp <file>` displays them without a pager.
Unchanged or untracked files are shown with `bat`. These functions replace
existing aliases or functions named `deltap` or `deltanp`.

### Dependencies and Git settings

#### Set up Debian, Ubuntu, or WSL

Run these commands inside Linux, not PowerShell. Start with a clone:

```sh
git clone https://github.com/LeaveTheCapital/bash-of-shame.git
cd bash-of-shame
```

If you already have a clone, change into its directory. Then run:

```sh
sh ./setup-delta-linux
```

The script checks for Git, zsh, delta, bat, and less. If any are missing, it
uses `sudo apt-get` to install their Debian or Ubuntu packages. It does not
require you to run the whole script with sudo. Older repositories may not
provide `git-delta`. If that happens, install delta using the
[upstream instructions](https://github.com/dandavison/delta#installation) and
rerun the script.

The script makes `batcat` available as `bat` in `~/.local/bin` when needed.
It refuses to overwrite an existing file or link there. If
`BASH_OF_SHAME_BIN_DIR` is set, the script uses that directory instead. Add a
custom directory to your shell's `PATH` yourself.

The script copies the bundled `SetiMonokai` theme into bat's configuration
directory and rebuilds bat's cache. Delta reads the same cache. Existing
unrelated themes are preserved, and a different theme with the same name is
not overwritten. You do not need to copy a cache from another machine. If
delta cannot read the rebuilt cache, install compatible bat and delta packages
and rerun setup.

The script runs `install-zsh-aliases` from the current checkout. The installer
pulls that checkout, updates the managed block in `${ZDOTDIR:-$HOME}/.zshrc`,
and installs the updater and `fetch-and-status` links. Existing aliases outside
the managed block are retained. The script does not change your current shell,
replace dotfiles, change your login shell, or change Git settings by default.
Open zsh to use the shortcuts, or run `source "${ZDOTDIR:-$HOME}/.zshrc"` in
an existing zsh session.

To also include the checkout's `pret/gitconfig` in your global Git settings,
run this instead:

```sh
sh ./setup-delta-linux --git-config
```

Repeating the command does not duplicate that include. The included settings
select delta as Git's pager, but later Git settings can override them. The
script warns if an existing global setting still selects another pager. It
does not overwrite that setting. Keep the checkout in place so Git can read
the included file.

#### Other platforms

The functions require zsh, Git, delta, and bat on your `PATH`. Install them
using your package manager or the official instructions for
[Git](https://git-scm.com/install/), [delta](https://github.com/dandavison/delta#installation),
and [bat](https://github.com/sharkdp/bat#installation). For example, with
Homebrew:

```sh
brew install git git-delta bat
```

Some distributions install `bat` as `batcat`. In that case, make it available
as `bat` on your `PATH` (for example, by adding a `bat` symlink in
`~/.local/bin`).

For the matching Git display settings, copy the relevant entries from
[`pret/gitconfig`](pret/gitconfig) into `~/.gitconfig`, or include that file
from your Git configuration. For the default checkout created by the installer:

```sh
git config --global --add include.path "$HOME/.local/share/bash-of-shame/pret/gitconfig"
```

Run this command only once. If you use a different checkout location, replace
the path with its absolute path. These settings make delta Git's pager globally.
The installer does not change Git settings.

Once Git, zsh, delta, bat, and less are available, run
`sh ./setup-delta-linux` from the checkout to install the bundled theme and
shortcuts. With all dependencies on `PATH`, this does not use apt or sudo.

## Other shell notes

For automatic ls on cd in git bash:

.bashrc

```
function cd {
    builtin cd "$@" && ls -aF
    }
```

or in bash_profile.sh

```
cd() { builtin cd "$@"; ls; }               # Always list directory contents upon 'cd'
```

to display full path in zsh rather than just current dir:

source: https://stackoverflow.com/questions/34623956/how-to-get-absolute-path-on-a-zsh-prompt?rq=1

`To preserve original prompt format (colors, git info and potentially other customisations before this one) except related to path info, you could append following to the end of ~/.zshrc:`

```
PROMPT=${PROMPT/\%c/\%~}
```

if nvm needs to be restarted every time in WSL2, add this to .zshrc
```
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion
```

to stop and restart WSL2

from elevated CMD prompt
```
net stop LxssManager
net start LxssManager
```

to automatically launch ssh-agent, add this to .zshrc
```
# ref: https://docs.github.com/en/github/authenticating-to-github/working-with-ssh-key-passphrases#auto-launching-ssh-agent-on-git-for-windows

env=~/.ssh/agent.env

agent_load_env () { test -f "$env" && . "$env" >| /dev/null ; }

agent_start () {
    (umask 077; ssh-agent >| "$env")
    . "$env" >| /dev/null ; }

agent_load_env

# agent_run_state: 0=agent running w/ key; 1=agent w/o key; 2= agent not running
agent_run_state=$(ssh-add -l >| /dev/null 2>&1; echo $?)

if [ ! "$SSH_AUTH_SOCK" ] || [ $agent_run_state = 2 ]; then
    agent_start
    ssh-add
elif [ "$SSH_AUTH_SOCK" ] && [ $agent_run_state = 1 ]; then
    ssh-add
fi

unset env
```

to map wsl2 to network drive in windows explorer
click Computer -> Map Network Drive -> `\\wsl$\Ubuntu-18.04\`

to find IP of WSL2 if localhost not working
```
ip addr show eth0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}'
```

to fix 'broken zsh path'
https://shapeshed.com/zsh-corrupt-history-file/
```
cd ~
mv .zsh_history .zsh_history_bad
strings .zsh_history_bad > .zsh_history
fc -R .zsh_history
```
