# Zsh shell

Zsh shell installs zsh and oh-my-zsh, links `~/.zshrc` and `~/.p10k.zsh`, clones Powerlevel10k, and sets zsh as the login shell. A new terminal then loads the aliases in `roles/zsh/aliases.zsh`, including `sys-info` and `cat` rewritten to `bat`.

## Sub-features

- `zsh-package` installs the `zsh` package.
- `zsh-ohmyzsh` runs the upstream oh-my-zsh installer when `~/.oh-my-zsh` is absent.
- `zsh-zshrc` links `~/.zshrc` to `roles/zsh/files/zshrc`.
- `zsh-p10k` clones Powerlevel10k and links `~/.p10k.zsh` to `roles/zsh/files/p10k.zsh`.
- `zsh-login-shell` sets the account's shell to `/usr/bin/zsh`.

## How to get to it (user POV)

- Run `dot-bootstrap zsh` and enter the sudo password, then open a new terminal.
- Run `dot-bootstrap` with no arguments. The zsh role is included.
- Run `p10k configure` later to regenerate `~/.p10k.zsh`. That replaces the linked file the role just wrote.

## Driving it with control-dotfiles

Preconditions:

- `control-dotfiles doctor` printed `doctor ok`.
- The disposable home has no `.zshrc`, `.p10k.zsh`, or `.oh-my-zsh`.
- GitHub is reachable. Check mode still runs `git ls-remote` for Powerlevel10k.

- **Preview the shell files.** Run `control-dotfiles drive zsh-shell`. The playbook exit in `observations.txt` is `playbook_exit=0`. `zsh : Symlink .zshrc` is `changed:` and `paths:` names `dest=$VERIFY_HOME/.zshrc` and the repo `roles/zsh/files/zshrc`. `zsh : Symlink .p10k.zsh` names `dest=$VERIFY_HOME/.p10k.zsh`.
- **Preview the theme clone.** `zsh : Powerlevel10k theme installation` is `changed:` and `paths:` names `dest=$VERIFY_HOME/.oh-my-zsh/custom/themes/powerlevel10k`. After the drive, that directory is absent (`verify_home_writes=none`).
- **Confirm install and login shell did not run.** `zsh : Install zsh`, `zsh : Install oh-my-zsh`, and `zsh : Set zsh as the default shell` are `skipping:` with `false_condition=not ansible_check_mode`.
- **Proof.** `stdout.txt` and `observations.txt` contain `login_home_unchanged=yes` and `apt_logs_unchanged=yes`. `tmux-session.txt` has a non-empty `TMUX=` value.

`zsh-package`, `zsh-ohmyzsh`, and `zsh-login-shell` are not verified. Check mode skips them. Opening a terminal and seeing the Powerlevel10k prompt is a separate entry that this drive does not reach.

## Gotchas

- A real `dot-bootstrap zsh` curls the oh-my-zsh installer and changes the login shell. Do not run it on a shared machine to finish the skipped sub-features.
- Powerlevel10k's check-mode result still contacts GitHub. If `git ls-remote` fails, the drive fails. Report that network precondition. Do not stub the clone.
- `changed` on the clone task is not a checkout. The theme directory must still be absent afterward.
- `ZSH_TMUX_AUTOSTART` in the linked zshrc starts tmux inside interactive zsh. This drive never starts zsh, so that autostart stays unverified.
- `p10k configure` rewrites `~/.p10k.zsh` and breaks the symlink. The drive's proof is the link prediction, not a configured prompt.
