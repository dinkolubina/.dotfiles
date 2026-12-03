# Git identity

Git identity links `~/.gitignore_global` at the repo ignore file and writes `~/.gitconfig` with the name, email, GitHub user, and aliases from `group_vars/local`.

## Sub-features

- `git-package` installs the `git` package when it is missing.
- `git-ignore-link` points `~/.gitignore_global` at `roles/git/files/gitignore_global.link`.
- `git-config` writes `~/.gitconfig` with `full_name`, `git_email`, and `git_user`.
- `git-backup` moves an existing `~/.gitconfig` to `~/.gitconfig.bak` before replacing it.

## How to get to it (user POV)

- Run `dot-bootstrap git` and enter the sudo password. Ansible links `~/.gitignore_global` and writes `~/.gitconfig`.
- Run `dot-bootstrap` with no arguments. The same git tasks run as part of the full playbook.
- Run `dot-bootstrap dry-run` to preview every role, including git, without being asked for a password.

## Driving it with control-dotfiles

Preconditions:

- `control-dotfiles doctor` printed `doctor ok`.
- The disposable home has no `.gitconfig` and no `.gitignore_global`.
- `group_vars/local` has `full_name: Dinko Lubina`, `git_email: lubinadinko@gmail.com`, and `git_user: dinkolubina`.

- **Preview the ignore link.** Run `control-dotfiles drive git-identity`. Exit code in `exit_code` is `0`. The `git : Link global gitignore file` section is `changed:` and its `paths:` line names `dest=$VERIFY_HOME/.gitignore_global` and `src=` ending in `roles/git/files/gitignore_global.link`.
- **Preview the identity file.** In the same output, `git : Make sure gitconfig is up to date` includes `name = Dinko Lubina`, `email = lubinadinko@gmail.com`, and `user = dinkolubina`.
- **Confirm the package task did not run.** `git : Install git` is `skipping:` with `false_condition=not ansible_check_mode`. `observations.txt` contains `apt_logs_unchanged=yes`.
- **Confirm nothing was written.** `observations.txt` contains `result=pass`, `verify_home_writes=none`, and `login_home_unchanged=yes`. `$VERIFY_HOME/.gitconfig` and `$VERIFY_HOME/.gitignore_global` are absent.
- **Proof.** `stdout.txt`, `exit_code`, `tmux-session.txt`, and `observations.txt` are in the evidence directory the command prints. `tmux-session.txt` has a non-empty `TMUX=` value.

`git-package` and `git-backup` are not verified by this drive. The package task is skipped, and `git : Back up gitconfig` is skipped with `false_condition=gitconfig_stat.stat.exists` because the disposable home has no config to move.

## Gotchas

- `dot-bootstrap git` applies the role and prompts for sudo. The harness must not run it. A host with passwordless sudo would `apt-get install git` as root.
- Check mode does not create `~/.gitconfig`. A recap of `failed=0` is not proof that the file exists. The proof is the diff plus the absent path.
- `git : Back up gitconfig` runs `mv ~/.gitconfig ~/.gitconfig.bak` without a shell, so a real apply does not expand `~` in that command. This drive does not reach that task.
- `dotfiles_user_home` follows `$HOME`. A drive whose stdout shows the login home as `dest` was not isolated.
- The rendered identity is the `group_vars/local` values above. Do not swap in another name to make the diff easier to read.
- A full `dot-bootstrap dry-run` continues into apt and stops when `/usr/bin/batcat` is missing. Use this feature's `--tags git` drive when the proof is the identity file.
