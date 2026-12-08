# Contributing

Thanks for helping improve bash-of-shame. Anyone can contribute through a
fork and pull request. Bug reports, documentation fixes, portable aliases, and
installer improvements are welcome.

## Before you start

- Search existing issues and pull requests for the same change. For a larger
  change, open an issue first so the approach can be discussed.
- Keep shortcuts portable where possible. Use `$HOME` instead of a machine's
  absolute home directory, and explain platform-specific commands.
- Do not commit shell history, credentials, tokens, private paths, or other
  personal data. The repository contains older dotfile snapshots, so review
  the files you stage carefully.

## Make a change

1. Fork `LeaveTheCapital/bash-of-shame` on GitHub.
2. Clone your fork and add the upstream repository as `upstream`:

   ```sh
   git clone https://github.com/YOUR-USERNAME/bash-of-shame.git
   cd bash-of-shame
   git remote add upstream https://github.com/LeaveTheCapital/bash-of-shame.git
   git switch -c describe-your-change
   ```

   Push your branch to your fork. You do not need write access to the upstream
   repository.
3. Make a focused change and update the README when behavior or usage changes.
4. Check shell syntax from the repository root:

   ```sh
   for file in install-zsh-aliases setup-delta-linux tests/setup-delta-linux.sh bash_profile.sh env.sh git-prompt.sh lang.sh perlbin.sh aliases.sh BBay/bash-windows/aliases.sh BBay/zsh_history_fix.sh; do sh -n "$file" || exit 1; done
   for file in zsh-aliases.zsh fetch-and-status.zsh pret/delta.zsh zsh/.zshrc BBay/.zshrc; do zsh -n "$file" || exit 1; done
   sh tests/setup-delta-linux.sh
   git diff --check
   ```

5. If you change the installer, try it with a disposable `HOME` and `ZDOTDIR`
   before using it with your real shell settings. The installer updates a Git
   checkout and writes to `.zshrc` and `~/.local/bin`.
6. Open a pull request from your fork's branch against `LeaveTheCapital/bash-of-shame`'s
   `main` branch. Describe the change, how you checked
   it, and any platform-specific behavior. Link a related issue if there is one.

GitHub runs the shell syntax, whitespace, and Linux setup checks for pull
requests. A maintainer reviews and merges contributions.

Contributors retain copyright in their contributions and agree to license them
under the repository's [MIT License](LICENSE).
