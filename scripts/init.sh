#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
SKILLS_DIR="$ROOT_DIR/skills"

if [ ! -d "$SKILLS_DIR" ]; then
  echo "skills directory not found: $SKILLS_DIR" >&2
  exit 1
fi

# The target already holds skills of its own (Codex keeps a system folder and
# whatever the user installed). Replacing that directory would delete them, so
# each skill is linked in separately instead.
link_skill_into() {
  target_dir="$1"
  mkdir -p "$target_dir"

  for skill in "$SKILLS_DIR"/*/; do
    [ -d "$skill" ] || continue
    name=$(basename -- "$skill")
    target="$target_dir/$name"

    if [ -e "$target" ]; then
      # Already present. On Windows this is usually a junction into the same
      # skill, which reads the source live and needs no refresh; on POSIX it is
      # a real file that the operator put there deliberately.
      echo "skip: $target exists (kept)"
      continue
    fi

    ln -s "$skill" "$target"
    echo "linked: $target -> $skill"
  done
}

# A link is recognised by what the platform reports about it. On Windows a
# junction is a directory, so no POSIX tool says "link"; the file attributes
# do. On POSIX `-L` is enough.
is_link_to() {
  [ -e "$1" ] || return 1
  [ -L "$1" ] && return 0
  case "${OSTYPE:-}" in
    msys*|cygwin*|win32*)
      attrib_output=$(cmd //c "attrib \"$1\"" 2>/dev/null) || return 1
      case "$attrib_output" in
        *J*|*S*) return 0 ;;
      esac
      return 1
      ;;
  esac
  resolved=$(readlink "$1" 2>/dev/null) || return 1
  [ -n "$resolved" ]
}

link_skills() {
  target="$1"
  parent=$(dirname -- "$target")

  mkdir -p "$parent"

  if is_link_to "$target"; then
    rm "$target"
  elif [ -e "$target" ]; then
    link_skill_into "$target"
    return 0
  fi

  ln -s "$SKILLS_DIR" "$target"
  echo "linked: $target -> $SKILLS_DIR"
}

link_skills "$HOME/.cursor/skills"
link_skills "$HOME/.trae/skills"
link_skills "$HOME/.codex/skills"

echo "done"
