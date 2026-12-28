# Dotfiles sync
alias dotfiles-push='cd ~/dotfiles && git add -A && git commit -m "update dotfiles" && gh auth switch --user wahans 2>/dev/null && git push && gh auth switch --user wh-cl 2>/dev/null'
alias dotfiles-pull='cd ~/dotfiles && git pull'
brewi() { brew install "$@" && brew bundle dump --force --file=~/dotfiles/Brewfile && dotfiles-push }

# Backup alias
alias backup-all='d=$(date +%Y%m%d); rm -rf ~/projects-backup-$d ~/spawner-skills-backup-$d ~/personal-backup-$d 2>/dev/null; cp -a ~/projects ~/projects-backup-$d && cp -a ~/Desktop/spawner-skills ~/spawner-skills-backup-$d && cp -a ~/Desktop/personal ~/personal-backup-$d && echo "Backup complete: $d"'

# Created by `pipx` on 2026-01-17 05:48:50
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/dotfiles/bin:$PATH"
alias cua='claude-usage log agent'
alias cus='claude-usage log skill'
alias codex-sync-macmini='sync-codex-setup.sh jwh@macmini'

# Load secrets from ~/.secrets/
[[ -f ~/.secrets/shell-exports.env ]] && source ~/.secrets/shell-exports.env

# Claude Code analytics dashboard
alias claude-stats='python3 ~/.claude/scripts/generate_dashboard.py -o ~/Desktop/claude-analytics.html && open ~/Desktop/claude-analytics.html'
# ANTHROPIC_API_KEY intentionally not exported in shells (removed 2026-12-28); supply it per command when needed.
export CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1

# Codex wrappers:
#   1. Refuse to launch interactive Codex from $HOME.
#   2. Default to a low-friction session (workspace-write sandbox, on-request approvals, web search).
#      `--full-auto` was removed from Codex; _CX_AUTO is its explicit equivalent.
#   3. Provide workspace-root entrypoints for CrossLayer and Personal sessions.
_CX_AUTO=(--sandbox workspace-write --ask-for-approval on-request)

cx() {
  if [[ "$PWD" == "$HOME" ]]; then
    echo "refusing: cd into a project directory first (e.g. ~/cl, ~/pn, or a project)"
    return 1
  fi
  if [[ $# -eq 0 ]]; then
    command codex "${_CX_AUTO[@]}" --search
  else
    command codex "$@"
  fi
}

cxcl() {
  cd ~/cl || return 1
  command codex "${_CX_AUTO[@]}" --search -p crosslayer
}

cxpn() {
  cd ~/pn || return 1
  command codex "${_CX_AUTO[@]}" --search -p personal
}

cxauto() {
  command codex exec -p automation "$@"
}

_cx_profile_args() {
  if [[ "$PWD" == "$HOME"/cl(|/*) ]]; then
    printf '%s\n' "-p crosslayer"
  elif [[ "$PWD" == "$HOME"/pn(|/*) ]]; then
    printf '%s\n' "-p personal"
  fi
}

cxclskill() {
  local skill="${1:-}"
  shift || true

  if [[ -z "$skill" ]]; then
    echo "usage: cxclskill <skill-name> [task]"
    return 1
  fi

  cd ~/cl || return 1

  local prompt="This is a CrossLayer Capital session. Active domain: CrossLayer. Apply only CrossLayer-domain context and memories. Use the ${skill} skill for this task."
  if [[ $# -gt 0 ]]; then
    prompt="${prompt}"$'\n\n'"Task: $*"
  fi

  command codex "${_CX_AUTO[@]}" --search -p crosslayer "$prompt"
}

cxcmd() {
  if [[ "$PWD" == "$HOME" ]]; then
    echo "refusing: cd into a project directory first (e.g. ~/cl, ~/pn, or a project)"
    return 1
  fi

  local command_name="${1:-}"
  shift || true

  if [[ -z "$command_name" ]]; then
    echo "usage: cxcmd <startup|checkpoint|review|debug|fix-issue|lint|tdd|refactor|pr|docs|security|security-audit|onboard|capture-learnings> [arguments]"
    return 1
  fi

  local skill=""
  local purpose=""
  case "$command_name" in
    startup) skill="starting-sessions"; purpose="run the startup workflow" ;;
    checkpoint) skill="checkpointing-work"; purpose="create a safe named checkpoint" ;;
    review) skill="reviewing-code"; purpose="review the requested code changes" ;;
    debug) skill="debugging-issues"; purpose="debug the issue systematically" ;;
    fix-issue) skill="fixing-github-issues"; purpose="resolve the GitHub issue end to end" ;;
    lint) skill="linting-code"; purpose="run linting and cleanup workflows" ;;
    tdd) skill="driving-tdd"; purpose="use a TDD workflow" ;;
    refactor) skill="refactoring-code"; purpose="run a safe refactor" ;;
    pr) skill="creating-prs"; purpose="prepare a pull request" ;;
    docs) skill="documenting-projects"; purpose="create or update documentation" ;;
    security|security-audit) skill="auditing-security"; purpose="run a security-focused audit" ;;
    onboard) skill="onboarding-codebases"; purpose="onboard into this codebase" ;;
    capture-learnings) skill="capturing-learnings"; purpose="capture durable learnings from this session" ;;
    *)
      echo "unknown Codex command: $command_name"
      echo "valid commands: startup checkpoint review debug fix-issue lint tdd refactor pr docs security security-audit onboard capture-learnings"
      return 1
      ;;
  esac

  local profile_args
  profile_args="$(_cx_profile_args)"

  local prompt="Use the ${skill} skill to ${purpose}."
  if [[ "$PWD" == "$HOME"/cl(|/*) ]]; then
    prompt="This is a CrossLayer Capital session. Active domain: CrossLayer. Apply only CrossLayer-domain context and memories. ${prompt}"
  elif [[ "$PWD" == "$HOME"/pn(|/*) ]]; then
    prompt="This is a personal project session. Active domain: Personal. Apply only personal-domain context and memories. ${prompt}"
  fi

  if [[ $# -gt 0 ]]; then
    prompt="${prompt}"$'\n\n'"Arguments: $*"
  fi

  if [[ -n "$profile_args" ]]; then
    command codex "${_CX_AUTO[@]}" --search ${(z)profile_args} "$prompt"
  else
    command codex "${_CX_AUTO[@]}" --search "$prompt"
  fi
}

cxagent() {
  local agent="${1:-}"
  shift || true

  if [[ -z "$agent" ]]; then
    echo "usage: cxagent <clea|dale|mara|iris|sage|carm|penn|scout|sophie|rex|kira> [task]"
    return 1
  fi

  case "$agent" in
    clea|dale|mara|iris|sage|carm|penn|scout|sophie|rex|kira) ;;
    *)
      echo "unknown CrossLayer agent: $agent"
      echo "valid agents: clea dale mara iris sage carm penn scout sophie rex kira"
      return 1
      ;;
  esac

  cd ~/cl || return 1

  local prompt="This is a CrossLayer Capital session. Active domain: CrossLayer. Apply only CrossLayer-domain context and memories. Use the ${agent} skill for this task."
  if [[ $# -gt 0 ]]; then
    prompt="${prompt}"$'\n\n'"Task: $*"
  fi

  command codex "${_CX_AUTO[@]}" --search -p crosslayer "$prompt"
}

clea() { cxagent clea "$@"; }
dale() { cxagent dale "$@"; }
mara() { cxagent mara "$@"; }
iris() { cxagent iris "$@"; }
sage() { cxagent sage "$@"; }
carm() { cxagent carm "$@"; }
penn() { cxagent penn "$@"; }
scout() { cxagent scout "$@"; }
sophie() { cxagent sophie "$@"; }
rex() { cxagent rex "$@"; }
kira() { cxagent kira "$@"; }
outlook() { cxclskill crosslayer-outlook "$@"; }
outlookcl() { cxclskill crosslayer-outlook "$@"; }

startup() { cxcmd startup "$@"; }
checkpoint() { cxcmd checkpoint "$@"; }
review() { cxcmd review "$@"; }
debug() { cxcmd debug "$@"; }
fix-issue() { cxcmd fix-issue "$@"; }
lint() { cxcmd lint "$@"; }
tdd() { cxcmd tdd "$@"; }
refactor() { cxcmd refactor "$@"; }
pr() { cxcmd pr "$@"; }
docs() { cxcmd docs "$@"; }
cxsecurity() { cxcmd security "$@"; }  # not `security`: that name is macOS's Keychain tool
security-audit() { cxcmd security-audit "$@"; }
onboard() { cxcmd onboard "$@"; }
capture-learnings() { cxcmd capture-learnings "$@"; }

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
  if [[ -z "$claude_bin" ]]; then
    # Fallback if nvm isn't loaded: newest nvm-installed claude (no version pin)
    claude_bin="$(ls -1 "$HOME"/.nvm/versions/node/*/bin/claude 2>/dev/null | sort -V | tail -1)"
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
