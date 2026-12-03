# Workstation dry-run

Workstation dry-run previews the whole playbook, in role order git, apt, snap, redis, tools, then zsh, without applying it. The user command is `dot-bootstrap dry-run`.

## Sub-features

- `dry-run-playbook` runs every role in check mode and prints a recap with `failed=0`.
- `dry-run-git` previews the gitignore link and `~/.gitconfig` before apt starts.
- `dry-run-packages` skips apt, snap, and redis changes that would need root.
- `dry-run-later-roles` previews tools and zsh after the Regolith links.

## How to get to it (user POV)

- Run `dot-bootstrap dry-run`.
- Run `dot-bootstrap syntax-check` to parse the playbook. That is a different command and does not preview tasks.
- Run `dot-bootstrap` with no arguments only when the machine should actually be changed. That is not a dry run.

## Driving it with control-dotfiles

Preconditions:

- `control-dotfiles doctor` printed `doctor ok`.
- `/usr/bin/batcat` and `/usr/bin/fdfind` exist, so the apt links can be predicted.
- GitHub is reachable, because tools and zsh still `git ls-remote` in check mode.
- `notify-send` may be present. The bootstrap script calls it after the playbook when the binary exists.

- **Run the user command.** Run `control-dotfiles drive workstation-dry-run`. The command inside the session is `bin/dot-bootstrap dry-run` with `HOME` set to the disposable directory. stdout starts with `Dry run started`.
- **Git preview.** Before any apt task, `git : Link global gitignore file` and `git : Make sure gitconfig is up to date` are `changed:`. This command does not pass `--diff`, so the rendered name and email are not in this output. Use the git identity drive when the proof needs that text.
- **Complete recap.** stdout ends with a `PLAY RECAP` whose `failed=` count is `0`. `observations.txt` contains `playbook_exit=0`, `verify_home_writes=none`, `login_home_unchanged=yes`, and `apt_logs_unchanged=yes`.
- **Proof.** `tmux-session.txt` has a non-empty `TMUX=` value. `dotfiles.retry` is absent in the repo (`dotfiles_retry=absent`).

When `/usr/bin/batcat` is missing, the journey fails. stdout includes `fatal:` for `apt : Add bat symlink to repoint from batcat` and `src file does not exist`. The exit code is non-zero. Snap, redis, tools, zsh, and the Regolith links did not run. Report that unmet precondition. Do not cite the earlier git `changed` lines as a completed dry-run.

## Gotchas

- `dot-bootstrap syntax-check` exiting `0` does not satisfy `dry-run-playbook`. It never reaches the bat link or the recap's task results.
- `dot-bootstrap dry-run` uses the default tags and the script's own flags. Do not add `--tags` and still call the result a full dry-run.
- Skipped lines from this command say `skipping:` and include `false_condition=` because the harness sets the verify callback. They still do not include the gitconfig diff.
- Check mode contacts GitHub for diff-so-fancy, badwolf, and Powerlevel10k once those tasks are reached. It must not create `~/opt` or `~/.oh-my-zsh`.
- The script still runs `notify-send` after a successful playbook when that binary exists. A desktop notification is a real side effect of the user command.
- A failed playbook writes `dotfiles.retry` next to `dotfiles.yml` unless `ANSIBLE_RETRY_FILES_ENABLED=false`. The harness sets that variable. `dotfiles_retry=absent` is part of the proof.
