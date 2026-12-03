# Apt packages and Regolith

Apt packages and Regolith upgrades apt, installs the package list in `roles/apt/defaults/main.yml`, removes `gnome-shell-extension-ubuntu-dock`, links `bat` and `fd` into `~/.local/bin`, and links the Regolith 3 Xresources file and i3 partial.

## Sub-features

- `apt-upgrade` upgrades installed apt packages.
- `apt-install` installs the CLI packages and `chromium-browser`.
- `apt-remove` removes `gnome-shell-extension-ubuntu-dock`.
- `apt-bat-fd` links `/usr/bin/batcat` to `~/.local/bin/bat` and `/usr/bin/fdfind` to `~/.local/bin/fd`.
- `apt-regolith` links `roles/apt/files/Xresources` to `~/.config/regolith3/Xresources` and `roles/apt/files/config` to `~/.config/regolith3/i3/config.d/90_custom`.

## How to get to it (user POV)

- Run `dot-bootstrap apt` and enter the sudo password.
- Run `dot-bootstrap` with no arguments. The apt role is included.
- After a real apply on a Regolith session, run `regolith-look refresh` to pick up the linked Xresources. The playbook does not run that refresh.
- `bat` and `fd` are the user-facing names. The apt packages are `bat` (`batcat`) and `fd-find` (`fdfind`).

## Driving it with control-dotfiles

Preconditions:

- `control-dotfiles doctor` printed `doctor ok`.
- `/usr/bin/batcat` and `/usr/bin/fdfind` exist. Doctor's `batcat=` and `fdfind=` lines say `present`.
- A Regolith 3 session is not required for the link prediction.

- **Preview package tasks.** Run `control-dotfiles drive apt-regolith`. `apt : Upgrade apt`, `apt : Install apt packages`, and `apt : Remove apt packages` are `skipping:` with `false_condition=not ansible_check_mode`.
- **Preview the local binaries.** `apt : Create ~/.local/bin directory for bat` is `changed:`. `apt : Add bat symlink to repoint from batcat` is `changed:` and `paths:` names `src=/usr/bin/batcat` and `dest=$VERIFY_HOME/.local/bin/bat`. `apt : Link fdfind to fd` names `src=/usr/bin/fdfind` and `dest=$VERIFY_HOME/.local/bin/fd`.
- **Preview Regolith.** `apt : Link custom Regolith Xresources` and `apt : Link custom Regolith i3 partial` are `changed:`. The partial's `paths:` line names `dest=$VERIFY_HOME/.config/regolith3/i3/config.d/90_custom` and `src=` ending in `roles/apt/files/config`.
- **Proof.** `observations.txt` contains `result=pass`, `verify_home_writes=none`, `login_home_unchanged=yes`, and `apt_logs_unchanged=yes`. The disposable home does not contain `.local/bin/bat` or the Regolith paths.

When `batcat` or `fdfind` is absent, this journey fails. `apt : Add bat symlink to repoint from batcat` is `fatal` with `src file does not exist` and `/usr/bin/batcat`. The Regolith tasks are not reached. Report that failure and the doctor line. Do not turn the fatal result into a pass.

`apt-upgrade`, `apt-install`, and `apt-remove` are not verified by a check-mode drive. `regolith-look refresh` is not part of the playbook and is not verified here.

## Gotchas

- A real apt run follows `package_upgrade: yes` and upgrades every installed package, then removes the Ubuntu dock extension. Do not apply the role to get past a missing `batcat`.
- The bat and fd link tasks omit `force: yes`. Check mode fails when the source binary is missing instead of predicting a dangling link.
- The i3 partial starts 1Password, Spotify, Firefox, a terminal, and VS Code, and it pins workspaces to `DP-1-1-1` and `DP-1-1-8`. Linking the file does not prove those outputs exist.
- `chromium-browser` is in the package list and is not installed by check mode.
- Skipped apt tasks still need `apt_logs_unchanged=yes`. A changed `/var/log/apt/history.log` means the run was not a dry run.
