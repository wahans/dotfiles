#!/bin/zsh
set -euo pipefail

target="${1:-jwh@macmini}"

if [[ "${target}" == "--help" || "${target}" == "-h" ]]; then
  echo "Usage: sync-codex-setup.sh [user@host]"
  echo "Default target: jwh@macmini"
  exit 0
fi

ssh "$target" 'mkdir -p ~/.codex ~/.codex/rules ~/.agents/skills ~/cl ~/pn ~/dotfiles ~/dotfiles/bin'

rsync -av \
  /Users/wallyhansen/.codex/config.toml \
  /Users/wallyhansen/.codex/AGENTS.md \
  "$target:~/.codex/"

rsync -av \
  /Users/wallyhansen/.codex/rules/default.rules \
  "$target:~/.codex/rules/"

rsync -av \
  /Users/wallyhansen/.agents/skills/starting-sessions \
  /Users/wallyhansen/.agents/skills/reviewing-code \
  /Users/wallyhansen/.agents/skills/capturing-learnings \
  /Users/wallyhansen/.agents/skills/checkpointing-work \
  /Users/wallyhansen/.agents/skills/debugging-issues \
  /Users/wallyhansen/.agents/skills/fixing-github-issues \
  /Users/wallyhansen/.agents/skills/linting-code \
  /Users/wallyhansen/.agents/skills/driving-tdd \
  /Users/wallyhansen/.agents/skills/refactoring-code \
  /Users/wallyhansen/.agents/skills/creating-prs \
  /Users/wallyhansen/.agents/skills/documenting-projects \
  /Users/wallyhansen/.agents/skills/auditing-security \
  /Users/wallyhansen/.agents/skills/onboarding-codebases \
  /Users/wallyhansen/.agents/skills/crosslayer-outlook \
  /Users/wallyhansen/.agents/skills/clea \
  /Users/wallyhansen/.agents/skills/dale \
  /Users/wallyhansen/.agents/skills/mara \
  /Users/wallyhansen/.agents/skills/iris \
  /Users/wallyhansen/.agents/skills/sage \
  /Users/wallyhansen/.agents/skills/carm \
  /Users/wallyhansen/.agents/skills/penn \
  /Users/wallyhansen/.agents/skills/scout \
  /Users/wallyhansen/.agents/skills/sophie \
  /Users/wallyhansen/.agents/skills/rex \
  /Users/wallyhansen/.agents/skills/kira \
  "$target:~/.agents/skills/"

rsync -av \
  /Users/wallyhansen/cl/AGENTS.md \
  "$target:~/cl/"

rsync -av \
  /Users/wallyhansen/pn/AGENTS.md \
  "$target:~/pn/"

rsync -av \
  /Users/wallyhansen/dotfiles/.zshrc \
  "$target:~/dotfiles/"

rsync -av \
  /Users/wallyhansen/dotfiles/bin/sync-codex-setup.sh \
  "$target:~/dotfiles/bin/"

echo "Codex setup synced to $target"
