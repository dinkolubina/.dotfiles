---
name: verify-dotfiles
description: "Drive the laptop dotfiles workstation playbook from an isolated HOME with control-dotfiles. Use to prove git identity, zsh, editor tools, apt/Regolith links, or a dot-bootstrap dry-run without applying packages or writing the login home."
---

# Verify dotfiles

The user-facing surface is the `bin/dot-bootstrap` CLI. It runs `dotfiles.yml` against `hosts` group `local` (`localhost`, `ansible_connection=local`). Tags are `git`, `apt`, `snap`, `redis`, `tools`, and `zsh`. There is no web UI. `b.yml` is a sudo smoke test and is not a verification target.

A real apply installs and upgrades apt packages, installs snaps, starts redis, curls oh-my-zsh, and changes the login shell. Verification never does that. It runs the same playbook in Ansible check mode against a disposable `HOME`, then checks that the login home, apt logs, and dpkg log did not change.

Two runs can proceed at once when each has its own `RUN_ID`, `/tmp/dotfiles-verify-$RUN_ID` home, and tmux session. Refusing to drive the login home beats sharing it.

## Launch

From the repository root:

```bash
chmod +x .cursor/skills/verify-dotfiles/scripts/control-dotfiles
.cursor/skills/verify-dotfiles/scripts/control-dotfiles launch
```

Launch is ready when it prints `ready`, a `run_id`, and `verify_home=/tmp/dotfiles-verify-<run-id>`. That directory is empty except for `.ansible/`, a `.dotfiles` symlink to this checkout, and `.verify-run`. The helper ignores an inherited `HOME`, `ANSIBLE_HOME`, and `ANSIBLE_LOCAL_TEMP`. It uses the login home for its own doctor commands and sets `HOME` to the disposable directory only inside the drive. Ansible is not installed by this command. If `ansible-playbook` is missing, launch fails closed; `dot-bootstrap` would `apt-get install ansible`, and that install stays unverified here.

Record `run_id`. Later commands default to the latest launch.

There is no server to wait for. Each drive starts its own tmux session named `dotfiles-verify-<run-id>`.

## Doctor

```bash
.cursor/skills/verify-dotfiles/scripts/control-dotfiles doctor
```

Doctor is read-only. Continue only when it prints `doctor ok` plus the ansible version, `verify_home`, `real_home`, and `session`. It fails when the disposable home is missing, is the login home from `getent passwd`, is not the home this launch created, or already contains `.gitconfig` or `.gitignore_global`. It also requires `tmux`, the `community.general` collection, and `callback_plugins/verify_dotfiles.py`.

`batcat=absent` or `fdfind=absent` does not fail the doctor. Those binaries are preconditions for the apt and full dry-run journeys, not for git identity.

## Drive

Read `features/README.md`, then the feature file. Run one feature per launch:

```bash
.cursor/skills/verify-dotfiles/scripts/control-dotfiles drive git-identity
```

The helper starts tmux session `dotfiles-verify-<run-id>` and runs this inside it, with `HOME` set to the disposable directory:

```bash
ANSIBLE_HOME="$VERIFY_HOME/.ansible" \
ANSIBLE_LOCAL_TEMP="$VERIFY_HOME/.ansible/tmp" \
ANSIBLE_RETRY_FILES_ENABLED=false \
ANSIBLE_NOCOLOR=true \
ANSIBLE_STDOUT_CALLBACK=verify_dotfiles \
ANSIBLE_CALLBACK_PLUGINS="$REPO/.cursor/skills/verify-dotfiles/callback_plugins" \
ansible-playbook -i "$VERIFY_HOME/.dotfiles/hosts" \
  "$VERIFY_HOME/.dotfiles/dotfiles.yml" --check --diff --tags git
```

`workstation-dry-run` is the exception. It runs `bin/dot-bootstrap dry-run` with the same `HOME` and Ansible environment. That script does not pass `--diff`.

The callback prints `false_condition=` on skipped tasks and `paths: dest=... src=...` on changed `file`, `template`, and `git` tasks. It does not print gathered facts or the environment. Do not add `-v`.

Stable task names:

- `git : Install git`
- `git : Link global gitignore file`
- `git : Back up gitconfig`
- `git : Make sure gitconfig is up to date`
- `apt : Add bat symlink to repoint from batcat`
- `zsh : Symlink .zshrc`
- `zsh : Powerlevel10k theme installation`
- `tools : Vimrc Symlink`

`result=pass` means the playbook exited 0, the login home and apt/dpkg logs match the launch snapshot, and the disposable home has no playbook files. For `git-identity` it also means the ignore-link and rendered config checks passed. Other feature files still have stdout bullets to read; `result=pass` does not by itself satisfy those bullets. A non-zero playbook exit is `result=fail`, and the stdout is left in place. Do not point `HOME` at the login home to make a task succeed.

## Evidence

The helper prints `evidence_dir=`. For a drive it is:

`.cursor/skills/verify-dotfiles/artifacts/<feature>/<run-id>/`

| File | What it proves |
| --- | --- |
| `command.txt` | The exact command and environment |
| `stdout.txt` | Task banners, skip conditions, diffs, and `paths:` lines |
| `stderr.txt` | Playbook errors |
| `exit_code` | Process status |
| `tmux-session.txt` | `TMUX=` set, so the command ran in the session |
| `observations.txt` | `result=pass` or `result=fail` and each failed check |
| `baseline.txt` and `baseline.after.txt` | Login-home paths and apt/dpkg logs before and after |
| `toplevel.txt` | Disposable home entries after the drive |
| `doctor.txt` | Doctor output copied from the launch record |

Launch also keeps `.cursor/skills/verify-dotfiles/artifacts/runs/<run-id>/` (`run.env`, `baseline.txt`, `doctor.txt`). Cleanup must leave both directories.

Proof has to show the action and the resulting state. For git identity that is the rendered `~/.gitconfig` diff (name, email, github user) and the predicted `~/.gitignore_global` link, plus a second view that neither path was created and the login home did not change. Check mode is accepted only because those files stay absent and `/var/log/apt/history.log`, `/var/log/apt/term.log`, and `/var/log/dpkg.log` keep the same size and mtime. A task named "check" is not itself the proof.

These stay unverified on a check-mode run, even when the recap says `failed=0`:

- `dot-bootstrap` with no arguments, and `dot-bootstrap git`, `apt`, `snap`, `redis`, `tools`, or `zsh`. Those apply as root and write the login home. `git`, `apt`, `tools`, and `zsh` also pass `--ask-become-pass`.
- Installing or upgrading apt packages. `package_upgrade: yes` means a real apt run upgrades the whole system. Check mode skips those tasks (`when: not ansible_check_mode`).
- Snap packages `code` and `spotify`.
- Installing redis and enabling `redis-server`.
- `npm install -g tldr`, `code --install-extension`, and the oh-my-zsh curl installer.
- Setting the login shell to zsh.
- Cloning diff-so-fancy, badwolf, or powerlevel10k. Check mode runs `git ls-remote` and does not create the directory. Confirm the directory is absent rather than trusting the task name.
- Replacing an existing `~/.gitconfig`, `~/.zshrc`, or `~/.vimrc`. The disposable home has none, so the backup tasks do not run.
- `notify-send` after `dot-bootstrap`. The script calls it whenever the binary exists, including after dry-run and syntax-check.
- The `sudo.ws` become path in `group_vars/local`. Doctor only reports whether `/usr/bin/sudo.ws` exists.
- `dot-bootstrap syntax-check`. It parses the playbook and does not predict task results.

`dot-bootstrap dry-run` on a machine without `/usr/bin/batcat` stops at `apt : Add bat symlink to repoint from batcat` with `src file does not exist`. Regolith links and every later role are not reached. Report that failure. Do not treat a git-only check as a full dry-run.

## Cleanup

```bash
.cursor/skills/verify-dotfiles/scripts/control-dotfiles cleanup
```

Cleanup kills tmux session `dotfiles-verify-<run-id>` and removes `/tmp/dotfiles-verify-<run-id>` after checking `.verify-run`. It does not kill by process name, and it does not delete `artifacts/`. Run it after a failed drive too.

Confirm the proof survived:

```bash
test ! -d /tmp/dotfiles-verify-$RUN_ID
test -f "$(.cursor/skills/verify-dotfiles/scripts/control-dotfiles evidence-dir git-identity --run-id "$RUN_ID")/observations.txt"
```

`evidence-dir` prints the feature directory for a run id. Use the feature that was driven.

## Helpers

- `.cursor/skills/verify-dotfiles/scripts/control-dotfiles` is the harness. Subcommands are `launch`, `doctor`, `drive <feature>`, `evidence-dir <feature>`, and `cleanup`. Pass `--run-id <run-id>` when the latest launch is not the one you mean.
- `.cursor/skills/verify-dotfiles/callback_plugins/verify_dotfiles.py` is the stdout callback the helper sets. It adds `false_condition=` and `paths:` lines. Do not invoke it by hand.

Keep the map honest with `/maintain-verification-skill` when roles, tags, or `bin/dot-bootstrap` change.
