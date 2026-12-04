#!/usr/bin/env bash
# Link skills and agents from this directory into the user-level folders
# each tool reads. Safe to re-run. Existing real files are left alone.
#
# Source layout (this directory):
#   skills/<name>/SKILL.md          portable skill
#   agents/<name>.md                markdown agent for Grok Build and Claude Code
#   agents/claude/<name>.md         same markdown agents, kept as a folder
#   agents/grok/<name>.md           same markdown agents, kept as a folder
#   agents/antigravity/<name>.md    Antigravity agent file
#   agents/antigravity/<name>/      Antigravity agent bundle (agent.md inside)
#   agents/codex/<name>.toml        Codex custom agent
#
# Skills are copied into ~/.cursor/skills so Grok Build can sync them to
# Cloud Agents. Symlinks in that folder are skipped by Sync Skills. After
# editing a skill here, run sync-skills.sh to refresh the copy.
#
# The same skills are linked, not copied, for the other tools, and those
# links point at this repository:
#   ~/.claude/skills/<name>
#   ~/.codex/skills                 (or $CODEX_HOME/skills)
#   ~/.gemini/config/skills
#
# Markdown agents:
#   agents/<name>.md, agents/claude, and agents/grok  ->  ~/.cursor/agents/
#   ~/.claude/agents points at ~/.cursor/agents
#
# ~/.agents/skills is not used. The Grok Build editor always reads that
# directory next to ~/.cursor/skills, so a second link lists the skill
# twice. ~/.codex/skills is the older Codex location, and Codex still
# reads it.
#
# When ~/.codex/skills or ~/.gemini/config/skills does not exist yet, that
# folder becomes one symlink to this repository's skills directory.
# ~/.claude/skills stays a real directory: it already holds other skills,
# and Claude Code writes account skills to ~/.claude/skills/synced.
#
# Codex agents are TOML and Antigravity agents use their own layout, so
# those stay in their own folders:
#   ~/.codex/agents/<name>.toml          (or $CODEX_HOME/agents)
#   ~/.gemini/config/agents/<name>
#
# Chat and Cowork inside the Claude app do not read ~/.claude/skills.
# Those skills are uploaded in Customize. This script does not touch that
# cache.
#
# Turn on Sync Skills for Cloud Agents in Grok Build. It uploads the real
# folders in ~/.cursor/skills.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: install.sh [--dry-run]

Symlink skills and agents from this directory into ~/.cursor, ~/.claude,
~/.codex, and ~/.gemini/config.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
CURSOR_SKILLS="$HOME/.cursor/skills"
CURSOR_AGENTS="$HOME/.cursor/agents"

SKILL_DIRS=(
  "$CLAUDE_HOME/skills"
  "$CODEX_HOME/skills"
  "$HOME/.gemini/config/skills"
)

AGENT_DIRS=(
  "$CLAUDE_HOME/agents"
)

linked=0
relinked=0
unlinked=0
unchanged=0
skipped=0

install_link() {
  local src="$1" dest="$2"

  if [[ -L "$dest" ]]; then
    if [[ "$(readlink "$dest")" == "$src" ]]; then
      unchanged=$((unchanged + 1))
      echo "ok      $dest"
      return
    fi
    if [[ "$DRY_RUN" == 1 ]]; then
      echo "relink  $dest -> $src"
    else
      ln -sfn "$src" "$dest"
      echo "relink  $dest -> $src"
    fi
    relinked=$((relinked + 1))
    return
  fi

  if [[ -e "$dest" ]]; then
    echo "skip    $dest already exists and is not a symlink" >&2
    skipped=$((skipped + 1))
    return
  fi

  if [[ "$DRY_RUN" == 1 ]]; then
    echo "link    $dest -> $src"
  else
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    echo "link    $dest -> $src"
  fi
  linked=$((linked + 1))
}

# Point dest at src when dest is missing or already a symlink.
# A real directory is left alone and the function returns 1.
link_directory() {
  local src="$1" dest="$2"

  if [[ -L "$dest" ]]; then
    install_link "$src" "$dest"
    return 0
  fi
  if [[ -d "$dest" ]]; then
    return 1
  fi
  if [[ -e "$dest" ]]; then
    echo "skip    $dest already exists and is not a symlink" >&2
    skipped=$((skipped + 1))
    return 1
  fi

  if [[ "$DRY_RUN" == 1 ]]; then
    echo "link    $dest -> $src"
  else
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    echo "link    $dest -> $src"
  fi
  linked=$((linked + 1))
  return 0
}

# Remove a symlink when it points at one of the given targets.
retire_link() {
  local dest="$1"
  shift
  local current src

  [[ -L "$dest" ]] || return 0
  current="$(readlink "$dest")"
  for src in "$@"; do
    [[ "$current" == "$src" ]] || continue
    if [[ "$DRY_RUN" == 1 ]]; then
      echo "unlink  $dest"
    else
      rm "$dest"
      echo "unlink  $dest"
    fi
    unlinked=$((unlinked + 1))
    return 0
  done
}

install_skills() {
  local skill name dir
  local -a names=()

  [[ -d "$ROOT/skills" ]] || return 0
  shopt -s nullglob
  for skill in "$ROOT/skills"/*; do
    [[ -d "$skill" ]] || continue
    name="$(basename "$skill")"
    if [[ ! -f "$skill/SKILL.md" ]]; then
      echo "skip    skills/$name (no SKILL.md)" >&2
      skipped=$((skipped + 1))
      continue
    fi
    if [[ "$name" == "synced" || "$name" == "anthropic-skills" ]]; then
      echo "skip    skills/$name (reserved by Claude Code)" >&2
      skipped=$((skipped + 1))
      continue
    fi
    names+=("$name")
    retire_link "$HOME/.agents/skills/$name" "$CURSOR_SKILLS/$name" "$skill"
  done
  shopt -u nullglob

  retire_link "$HOME/.agents/skills" "$CURSOR_SKILLS" "$ROOT/skills"
  if [[ "$DRY_RUN" == 1 ]]; then
    "$ROOT/sync-skills.sh" --dry-run
  else
    "$ROOT/sync-skills.sh"
  fi

  if [[ ${#names[@]} -eq 0 ]]; then
    echo "no skills in $ROOT/skills"
    return 0
  fi

  for dir in "${SKILL_DIRS[@]}"; do
    if link_directory "$ROOT/skills" "$dir"; then
      continue
    fi
    for name in "${names[@]}"; do
      install_link "$ROOT/skills/$name" "$dir/$name"
    done
  done
}

install_agent_files() {
  local src_dir="$1" dest_dir="$2" ext="$3"
  local file

  [[ -d "$src_dir" ]] || return 0
  shopt -s nullglob
  for file in "$src_dir"/*."$ext"; do
    [[ -f "$file" ]] || continue
    install_link "$file" "$dest_dir/$(basename "$file")"
  done
  shopt -u nullglob
}

install_shared_agents() {
  local src file name dir
  local -a names=()

  shopt -s nullglob
  for file in "$ROOT/agents"/*.md; do
    [[ -f "$file" ]] || continue
    name="$(basename "$file")"
    names+=("$name")
    install_link "$file" "$CURSOR_AGENTS/$name"
  done
  for src in "$ROOT/agents/claude" "$ROOT/agents/grok"; do
    [[ -d "$src" ]] || continue
    for file in "$src"/*.md; do
      [[ -f "$file" ]] || continue
      name="$(basename "$file")"
      names+=("$name")
      install_link "$file" "$CURSOR_AGENTS/$name"
    done
  done
  shopt -u nullglob

  for dir in "${AGENT_DIRS[@]}"; do
    if link_directory "$CURSOR_AGENTS" "$dir"; then
      continue
    fi
    for name in "${names[@]}"; do
      install_link "$CURSOR_AGENTS/$name" "$dir/$name"
    done
  done

  retire_link "$HOME/.grok/agents" "$CURSOR_AGENTS"
}

install_antigravity_agents() {
  local src_dir="$ROOT/agents/antigravity"
  local dest_dir="$HOME/.gemini/config/agents"
  local entry name

  [[ -d "$src_dir" ]] || return 0
  shopt -s nullglob
  for entry in "$src_dir"/*; do
    name="$(basename "$entry")"
    if [[ -d "$entry" && -f "$entry/agent.md" ]]; then
      install_link "$entry" "$dest_dir/$name"
    elif [[ -f "$entry" && "$entry" == *.md ]]; then
      install_link "$entry" "$dest_dir/$name"
    else
      echo "skip    agents/antigravity/$name (want <name>.md or <name>/agent.md)" >&2
      skipped=$((skipped + 1))
    fi
  done
  shopt -u nullglob
}

install_skills
install_shared_agents
install_antigravity_agents
install_agent_files "$ROOT/agents/codex" "$CODEX_HOME/agents" toml

echo
if [[ "$DRY_RUN" == 1 ]]; then
  echo "dry run: $linked to link, $relinked to relink, $unlinked to unlink, $unchanged already linked, $skipped skipped"
else
  echo "done: $linked linked, $relinked relinked, $unlinked unlinked, $unchanged already linked, $skipped skipped"
fi
