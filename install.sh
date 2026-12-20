#!/usr/bin/env bash
# Install skillnest:
#   curl -fsSL https://raw.githubusercontent.com/tungg-it/skillnest/main/install.sh | bash
set -euo pipefail

URL="${SKILLNEST_URL:-https://github.com/tungg-it/skillnest.git}"
DIR="${SKILLNEST_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/skillnest}"
BIN="${SKILLNEST_BIN:-$HOME/.local/bin}"

command -v git >/dev/null || { echo "skillnest needs git" >&2; exit 1; }

if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only --quiet
else
  mkdir -p "$(dirname "$DIR")"
  git clone --quiet --depth 1 "$URL" "$DIR"
fi
mkdir -p "$BIN"
ln -sf "$DIR/bin/skillnest" "$BIN/skillnest"

echo "✓ installed skillnest → $BIN/skillnest"
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "! add $BIN to your PATH, e.g.:  echo 'export PATH=\"$BIN:\$PATH\"' >> ~/.bashrc" ;;
esac
cat <<'NEXT'

Next:
  skillnest init            # first machine: put the skills you have into ~/skills (a git repo)
  skillnest clone <url>     # other machines: clone that repo and link everything
NEXT
