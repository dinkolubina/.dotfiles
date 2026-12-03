# Editor and CLI tools

Editor and CLI tools clone diff-so-fancy and the Badwolf vim theme, link `~/.vimrc` and the VS Code user settings, and install tldr plus the VS Code extensions listed in `roles/tools/defaults/main.yml`.

## Sub-features

- `tools-diff-so-fancy` clones `https://github.com/so-fancy/diff-so-fancy.git` to `~/opt/diff-so-fancy`.
- `tools-tldr` installs the `tldr` npm package globally.
- `tools-vscode-extensions` installs each extension with `code --install-extension`.
- `tools-vscode-config` links `settings.json` and `keybindings.json` into `~/.config/Code/User/`.
- `tools-vim` links Badwolf into `~/.vim/colors/badwolf.vim` and links `~/.vimrc` to `roles/tools/files/vimrc`.

## How to get to it (user POV)

- Run `dot-bootstrap tools` and enter the sudo password, then open Vim and VS Code.
- Run `dot-bootstrap` with no arguments. The tools role is included.
- In Vim, the status line and color scheme come from the linked `~/.vimrc` (`colorscheme badwolf`).
- In VS Code, the window uses the linked settings. The theme value in `roles/tools/files/settings.json` is `Dracula`.

## Driving it with control-dotfiles

Preconditions:

- `control-dotfiles doctor` printed `doctor ok`.
- The disposable home has no `opt/diff-so-fancy`, `opt/badwolf`, `.vimrc`, or `.config/Code`.
- GitHub is reachable for the two clone tasks.

- **Preview the clones.** Run `control-dotfiles drive editor-tools`. `tools : Download diff-so-fancy` and `tools : Download badwolf theme` are `changed:` and their `paths:` lines name `dest=$VERIFY_HOME/opt/diff-so-fancy` and `dest=$VERIFY_HOME/opt/badwolf`. Both directories are absent afterward.
- **Preview the editor links.** `tools : Symlink VSCode settings`, `tools : Symlink VSCode keybindings`, and `tools : Vimrc Symlink` are `changed:`. The vimrc `paths:` line names `dest=$VERIFY_HOME/.vimrc` and `src=` ending in `roles/tools/files/vimrc`. The settings link names `dest=$VERIFY_HOME/.config/Code/User/settings.json`.
- **Confirm install tasks did not run.** `tools : Install tldr with npm` and `tools : Install vscode extensions` are `skipping:` with `false_condition=not ansible_check_mode`.
- **Proof.** `observations.txt` contains `verify_home_writes=none`, `login_home_unchanged=yes`, and `playbook_exit=0`.

`tools-tldr` and `tools-vscode-extensions` are not verified. A link prediction does not show the Dracula theme inside VS Code or Badwolf inside Vim. Those applications are not opened.

## Gotchas

- Check mode for the git clones runs `git ls-remote` and does not create `~/opt`. A missing network fails the drive.
- `tools : Install Badwolf theme` can predict a link while the clone directory is still absent, because that task sets `force: yes`. The absent directory is the proof that the theme file was not installed.
- `code --install-extension` is skipped entirely in check mode, including the `ignore_errors` behavior. A green check does not mean the extensions installed.
- Global `npm install` and a real clone write outside the disposable home only when the role is applied. Do not apply the role to supply `tldr` or `code`.
- Backing up an existing `~/.vimrc` is skipped when the disposable home has no vimrc. That backup stays unverified.
