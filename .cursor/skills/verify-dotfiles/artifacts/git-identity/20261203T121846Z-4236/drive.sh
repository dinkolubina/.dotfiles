#!/bin/bash
set -u
export HOME=/tmp/dotfiles-verify-20261203T121846Z-4236
export PATH=/usr/local/cargo/bin:/exec-daemon:/exec-daemon/tools:/usr/local/cargo/bin:/home/ubuntu/.nvm/versions/node/v22.23.4/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export ANSIBLE_HOME=/tmp/dotfiles-verify-20261203T121846Z-4236/.ansible
export ANSIBLE_LOCAL_TEMP=/tmp/dotfiles-verify-20261203T121846Z-4236/.ansible/tmp
export ANSIBLE_RETRY_FILES_ENABLED=false
export ANSIBLE_NOCOLOR=true
export ANSIBLE_STDOUT_CALLBACK=verify_dotfiles
export ANSIBLE_CALLBACK_PLUGINS=/agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/callback_plugins
cd "$HOME"
printf 'TMUX=%s\n' "${TMUX-}" > /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/tmux-session.txt
printf 'started\n' > /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/started.txt
set +e
if [[ tag == dry-run ]]; then
  /agent/repos/.dotfiles/bin/dot-bootstrap dry-run > /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/stdout.txt 2> /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/stderr.txt
else
  /usr/bin/ansible-playbook -i /tmp/dotfiles-verify-20261203T121846Z-4236/.dotfiles/hosts /tmp/dotfiles-verify-20261203T121846Z-4236/.dotfiles/dotfiles.yml --check --diff --tags git > /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/stdout.txt 2> /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/stderr.txt
fi
ec=$?
printf '%s\n' "$ec" > /agent/repos/.dotfiles/.cursor/skills/verify-dotfiles/artifacts/git-identity/20261203T121846Z-4236/exit_code
exit 0
