# Dotfiles verification map

This directory is the maintained source for verifying the workstation playbook the way its user runs it: `bin/dot-bootstrap` and the tagged roles in `dotfiles.yml`. Read this index before driving, then use the matching feature file.

## Baseline preconditions

- Launch with `control-dotfiles launch` so `HOME` is `/tmp/dotfiles-verify-$RUN_ID` and that directory's `.dotfiles` symlink is this checkout.
- Run `control-dotfiles doctor` and require `doctor ok`, the disposable home, and the login home.
- The disposable home has no `.gitconfig` and no `.gitignore_global`.
- `ansible-playbook`, `tmux`, and the `community.general` collection are already installed.
- Never drive a login home, and never run `dot-bootstrap` without `dry-run` or `syntax-check`.

## Driving conventions

- Start every recipe from a fresh launch unless the feature says otherwise.
- Treat every command as literal. Keep tags and flags unchanged.
- Run playbook actions through `control-dotfiles drive <feature>`.
- `result=pass` means exit 0, an unchanged login home, and no playbook files in the disposable home. Git identity also checks the rendered config. Read the feature bullets for the rest.
- Restore nothing in the login home; the drive must not have changed it.
- Leave `artifacts/` in place during cleanup.

## Proof and skip reporting

- Capture the playbook output and the resulting files, not only the recap line.
- Check-mode proof includes the task diff or `paths:` line and a second view that the destination is still absent.
- Side effects to disprove: new files in the disposable home, changes under the login home, and growth of the apt or dpkg logs.
- Record the feature id and `run_id` with every artifact.
- Report an unreachable path with the command and the unmet precondition.
- Do not report a skipped entry point as verified through a different tag.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph describing the user-visible behavior. It then uses exactly four H2 sections in this order.

1. `Sub-features` lists short IDs with one line for each behavior.
2. `How to get to it (user POV)` lists every user entry point.
3. `Driving it with control-dotfiles` starts with `Preconditions:` and uses labeled bullets that pair each user action with an exact command and observable result.
4. `Gotchas` lists traps that can waste or invalidate a verification run.

Keep implementation details out of the map. Name only user paths, stable handles, required state, commands, and observable proof.

## Features

- [Git identity](./git-identity.md) covers the global gitignore link and the rendered `~/.gitconfig` in check mode.
- [Zsh shell](./zsh-shell.md) covers the zshrc and Powerlevel10k links. Package install, oh-my-zsh, and the login shell stay skipped in check mode.
- [Editor and CLI tools](./editor-tools.md) covers VS Code settings, vimrc, and the diff-so-fancy and badwolf clones as check-mode predictions.
- [Apt packages and Regolith](./apt-regolith.md) covers package tasks, bat and fd links, and the Regolith 3 config links.
- [Workstation dry-run](./workstation-dry-run.md) covers `dot-bootstrap dry-run` across every role.
