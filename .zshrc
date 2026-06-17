# Dotfiles sync
alias dotfiles-push='cd ~/dotfiles && git add -A && git commit -m "update dotfiles" && gh auth switch --user wahans 2>/dev/null && git push && gh auth switch --user wh-cl 2>/dev/null'
alias dotfiles-pull='cd ~/dotfiles && git pull'
brewi() { brew install "$@" && brew bundle dump --force --file=~/dotfiles/Brewfile && dotfiles-push }

# Backup alias
alias backup-all='d=$(date +%Y%m%d); rm -rf ~/projects-backup-$d ~/spawner-skills-backup-$d ~/personal-backup-$d 2>/dev/null; cp -a ~/projects ~/projects-backup-$d && cp -a ~/Desktop/spawner-skills ~/spawner-skills-backup-$d && cp -a ~/Desktop/personal ~/personal-backup-$d && echo "Backup complete: $d"'

# Created by `pipx` on 2026-01-17 05:48:50
export PATH="$PATH:/Users/wallyhansen/.local/bin"
alias cua='claude-usage log agent'
alias cus='claude-usage log skill'

# Load secrets from ~/.secrets/
[[ -f ~/.secrets/shell-exports.env ]] && source ~/.secrets/shell-exports.env

# Claude Code analytics dashboard
alias claude-stats='python3 ~/.claude/scripts/generate_dashboard.py -o ~/Desktop/claude-analytics.html && open ~/Desktop/claude-analytics.html'
# ANTHROPIC_API_KEY loaded from ~/.secrets/shell-exports.env
export CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1

# Claude Code wrapper:
#   1. Refuse to launch from $HOME (home-dir sessions lack project scoping;
#      historically drove ~1.4B tokens of waste — see
#      ~/.claude/lessons/token-efficiency.md L8).
#   2. Launch in auto mode (settings.json defaultMode: auto).
claude() {
  if [[ "$PWD" == "$HOME" ]]; then
    echo "refusing: cd into a project directory first (e.g. ~/cl, ~/pn, or a project)"
    return 1
  fi
  # To bypass permissions for a session: command claude --dangerously-skip-permissions
  local claude_bin
  claude_bin="$(whence -p claude 2>/dev/null)"
  if [[ -z "$claude_bin" && -x "$HOME/.nvm/versions/node/v24.12.0/bin/claude" ]]; then
    claude_bin="$HOME/.nvm/versions/node/v24.12.0/bin/claude"
  fi
  if [[ -z "$claude_bin" ]]; then
    echo "claude not found: nvm may not be loaded; try 'source ~/.zprofile' or reinstall Claude Code"
    return 127
  fi
  "$claude_bin" "$@"
}

# Git worktree Claude sessions
# Usage: wt-setup <repo-path> to create worktrees, then za/zb/zc to jump in
WT_BASE="$HOME/worktrees"
alias za='cd "$WT_BASE/a" 2>/dev/null && claude || echo "No worktree at $WT_BASE/a — run wt-setup first"'
alias zb='cd "$WT_BASE/b" 2>/dev/null && claude || echo "No worktree at $WT_BASE/b — run wt-setup first"'
alias zc='cd "$WT_BASE/c" 2>/dev/null && claude || echo "No worktree at $WT_BASE/c — run wt-setup first"'

# Create worktrees for a repo: wt-setup ~/projects/myapp [branch-a] [branch-b] [branch-c]
wt-setup() {
  local repo="${1:?Usage: wt-setup <repo-path> [branch-a] [branch-b] [branch-c]}"
  local ba="${2:-main}" bb="${3:-main}" bc="${4:-main}"
  mkdir -p "$WT_BASE"
  git -C "$repo" worktree add "$WT_BASE/a" "$ba" 2>/dev/null || git -C "$repo" worktree add "$WT_BASE/a" -b "wt-a" "$ba"
  git -C "$repo" worktree add "$WT_BASE/b" "$bb" 2>/dev/null || git -C "$repo" worktree add "$WT_BASE/b" -b "wt-b" "$bb"
  git -C "$repo" worktree add "$WT_BASE/c" "$bc" 2>/dev/null || git -C "$repo" worktree add "$WT_BASE/c" -b "wt-c" "$bc"
  echo "Worktrees ready: za (a), zb (b), zc (c)"
}

# Remote-control with auto-tmux and permissions prompt
rc() {
  local session="${1:-rc}"
  echo "Run without permission checks? (y/n)"
  read REPLY
  local flags=""
  [[ "$REPLY" == "y" ]] && flags="--dangerously-skip-permissions"
  if [ -z "$TMUX" ]; then
    tmux new-session -A -s "$session" "claude $flags remote-control"
  else
    claude $flags remote-control
  fi
}

# direnv - auto-switch env vars by directory
eval "$(direnv hook zsh)"

# Machine-specific overrides
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Tear down worktrees: wt-clean <repo-path>
wt-clean() {
  local repo="${1:?Usage: wt-clean <repo-path>}"
  git -C "$repo" worktree remove "$WT_BASE/a" 2>/dev/null
  git -C "$repo" worktree remove "$WT_BASE/b" 2>/dev/null
  git -C "$repo" worktree remove "$WT_BASE/c" 2>/dev/null
  echo "Worktrees removed"
}

# bun completions
[ -s "/Users/wallyhansen/.bun/_bun" ] && source "/Users/wallyhansen/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
