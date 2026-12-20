#!/usr/bin/env bash
# Install agent-skills:
#   curl -fsSL https://raw.githubusercontent.com/tungg-it/agent-skills/main/install.sh | bash
set -euo pipefail

URL="${AGENT_SKILLS_URL:-https://github.com/tungg-it/agent-skills.git}"
DIR="${AGENT_SKILLS_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/agent-skills}"
BIN="${AGENT_SKILLS_BIN:-$HOME/.local/bin}"

command -v git >/dev/null || { echo "agent-skills needs git" >&2; exit 1; }

if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only --quiet
else
  mkdir -p "$(dirname "$DIR")"
  git clone --quiet --depth 1 "$URL" "$DIR"
fi
mkdir -p "$BIN"
ln -sf "$DIR/bin/agent-skills" "$BIN/agent-skills"

echo "✓ installed agent-skills → $BIN/agent-skills"
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "! add $BIN to your PATH, e.g.:  echo 'export PATH=\"$BIN:\$PATH\"' >> ~/.bashrc" ;;
esac
cat <<'NEXT'

Next:
  agent-skills init            # first machine: put the skills you have into ~/skills (a git repo)
  agent-skills clone <url>     # other machines: clone that repo and link everything
NEXT
