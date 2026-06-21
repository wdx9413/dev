#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
SKILLS_DIR="$ROOT_DIR/skills"

if [ ! -d "$SKILLS_DIR" ]; then
  echo "skills directory not found: $SKILLS_DIR" >&2
  exit 1
fi

link_skills() {
  target="$1"
  parent=$(dirname -- "$target")

  mkdir -p "$parent"

  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    echo "skip: $target exists and is not a symlink"
    echo "      rename or remove it manually, then run this script again"
    return 0
  fi

  ln -s "$SKILLS_DIR" "$target"
  echo "linked: $target -> $SKILLS_DIR"
}

link_skills "$HOME/.cursor/skills"
link_skills "$HOME/.trae/skills"
link_skills "$HOME/.ｃｏｄｅｘ/skills"

echo "done"
