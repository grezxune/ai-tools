#!/usr/bin/env bash
# Links the global rules and each skill in this repo into $HOME for Claude
# Code and Codex.
#
# Safe to re-run. A real file or folder at a destination is moved to
# <dest>.bak.<timestamp> before the link is made. A link this repo made for a
# skill or command it no longer has is removed.
#
# ~/.claude/skills is a real folder, so skills from several repos and tools sit
# in it side by side, each linked or installed on its own. ~/.agents/skills
# links to it, so Codex reads the same folder.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SKILLS="$HOME/.claude/skills"
CODEX_SKILLS="$HOME/.agents/skills"

link() {
  local source="$1" dest="$2"

  if [ ! -e "$source" ]; then
    echo "skip    $source (missing)"
    return
  fi

  # Compare the link itself, not where it resolves, so a link that reaches
  # the source through another link gets replaced with a direct one.
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$source" ]; then
    echo "ok      $dest"
    return
  fi

  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ]; then
    rm "$dest"
  elif [ -e "$dest" ]; then
    local backup
    backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    echo "backup  $dest -> $backup"
  fi

  ln -s "$source" "$dest"
  echo "linked  $dest -> $source"
}

link "$REPO/rules/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link "$REPO/rules/AGENTS.md" "$HOME/.codex/AGENTS.md"

# Before 2026-12-12, ~/.claude/skills was a link to this repo's skills/ folder,
# so other tools installed their skills in here. Make it a real folder and move
# every skill this repo doesn't track out to it.
if [ -L "$SKILLS" ] && [ "$(readlink "$SKILLS")" = "$REPO/skills" ]; then
  rm "$SKILLS"
  mkdir -p "$SKILLS"
  echo "folder  $SKILLS (was a link to $REPO/skills)"
  for entry in "$REPO"/skills/* "$REPO"/skills/.[!.]*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    if ! git -C "$REPO" ls-files --error-unmatch "skills/$name" >/dev/null 2>&1; then
      mv "$entry" "$SKILLS/$name"
      echo "moved   $name -> $SKILLS/$name"
    fi
  done
fi
if [ -L "$SKILLS" ]; then
  echo "stop: $SKILLS is a link to $(readlink "$SKILLS"). Skills from more than one place need a real folder there. Replace the link with a folder, then run this again." >&2
  exit 1
fi
mkdir -p "$SKILLS"

for skill in "$REPO"/skills/*/; do
  name="$(basename "$skill")"
  link "$REPO/skills/$name" "$SKILLS/$name"
done

# A skill that left this repo leaves a dangling link behind.
for entry in "$SKILLS"/* "$SKILLS"/.[!.]*; do
  [ -L "$entry" ] || continue
  case "$(readlink "$entry")" in
    "$REPO"/skills/*)
      if [ ! -e "$entry" ]; then
        rm "$entry"
        echo "removed $entry (no such skill here now)"
      fi
      ;;
  esac
done

link "$SKILLS" "$CODEX_SKILLS"

# The ai-tools command moved to grez-standards as grez.
old="$HOME/.local/bin/ai-tools"
if [ -L "$old" ] && [ "$(readlink "$old")" = "$REPO/bin/ai-tools" ] && [ ! -e "$old" ]; then
  rm "$old"
  echo "removed $old (the command is grez now, from grez-standards)"
fi
