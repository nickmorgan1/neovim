#!/usr/bin/env bash
# Copy skills from this repository into ~/.cursor/skills.
#
# Grok Build's Sync Skills for Cloud Agents uploads real folders in that
# directory and skips symlinks. Run this after changing a skill here, with
# Grok Build open, and the cloud copy updates shortly after the files land.
#
# A skill folder this script created is marked with .synced-from-ai-tooling.
# Later runs refresh those copies and remove one when the skill is gone
# from this repository. A folder you created yourself is left alone.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CURSOR_SKILLS:-$HOME/.cursor/skills}"
MARKER=".synced-from-ai-tooling"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: sync-skills.sh [--dry-run]

Copy skills/<name> from this repository into ~/.cursor/skills/<name>
so Grok Build can sync them to Cloud Agents.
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

"$ROOT/validate-skills.sh"

copied=0
updated=0
removed=0
unchanged=0
skipped=0

owned_copy() {
  local dest="$1"
  [[ -d "$dest" && ! -L "$dest" && -f "$dest/$MARKER" ]]
}

# File contents only. The marker is written by this script and is not part
# of the skill. openrsync's --dry-run prints nothing, so it cannot be used
# to decide whether a copy is current.
fingerprint() {
  local dir="$1"
  (
    cd "$dir" || exit 1
    find . -type f ! -name "$MARKER" -exec shasum -a 256 {} \; | sort
  )
}

copy_skill() {
  local src="$1" dest="$2" name="$3"

  if [[ -L "$dest" ]]; then
    :
  elif [[ -d "$dest" ]]; then
    if [[ ! -f "$dest/$MARKER" ]]; then
      echo "skip    $dest (not created by sync-skills.sh)" >&2
      skipped=$((skipped + 1))
      return
    fi
  elif [[ -e "$dest" ]]; then
    echo "skip    $dest already exists and is not a skill directory" >&2
    skipped=$((skipped + 1))
    return
  fi

  if owned_copy "$dest" && [[ "$(fingerprint "$src")" == "$(fingerprint "$dest")" ]]; then
    unchanged=$((unchanged + 1))
    echo "ok      $dest"
    return
  fi

  local verb="copy"
  if [[ -e "$dest" ]]; then
    verb="update"
    updated=$((updated + 1))
  else
    copied=$((copied + 1))
  fi

  if [[ "$DRY_RUN" == 1 ]]; then
    echo "$verb    $dest"
    return
  fi

  rm -rf "$dest"
  mkdir -p "$dest"
  rsync -a --delete --exclude "$MARKER" "$src/" "$dest/"
  printf '%s\n' "$ROOT/skills/$name" > "$dest/$MARKER"
  echo "$verb    $dest"
}

remove_stale() {
  local dest name
  [[ -d "$DEST" ]] || return 0
  shopt -s nullglob
  for dest in "$DEST"/*; do
    [[ -d "$dest" && ! -L "$dest" ]] || continue
    name="$(basename "$dest")"
    [[ -f "$dest/$MARKER" ]] || continue
    [[ -d "$ROOT/skills/$name" && -f "$ROOT/skills/$name/SKILL.md" ]] && continue
    if [[ "$DRY_RUN" == 1 ]]; then
      echo "remove  $dest"
    else
      rm -rf "$dest"
      echo "remove  $dest"
    fi
    removed=$((removed + 1))
  done
  shopt -u nullglob
}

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
  copy_skill "$skill" "$DEST/$name" "$name"
done
shopt -u nullglob

remove_stale

echo
if [[ "$DRY_RUN" == 1 ]]; then
  echo "dry run: $copied to copy, $updated to update, $removed to remove, $unchanged current, $skipped skipped"
else
  echo "synced: $copied copied, $updated updated, $removed removed, $unchanged current, $skipped skipped"
fi
