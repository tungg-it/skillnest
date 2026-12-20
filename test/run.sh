#!/usr/bin/env bash
# End-to-end tests. Every case runs in a throwaway $HOME; nothing real is touched.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/bin/agent-skills"
WORK="$(cd "$(mktemp -d "${TMPDIR:-/tmp}/agent-skills-test.XXXXXX")" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT

PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "  ok   $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  FAIL $1"; }
check() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
is_link_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export NO_COLOR=1

machine() { # machine <name>: fresh HOME with no claude CLI on PATH
  export HOME="$WORK/$1"
  mkdir -p "$HOME"
  unset XDG_CONFIG_HOME CLAUDE_CONFIG_DIR CODEX_HOME AGENT_SKILLS_REPO AGENT_SKILLS_TARGETS
  export PATH="/usr/bin:/bin"
}
skill() { mkdir -p "$1"; printf -- '---\nname: %s\ndescription: test\n---\n%s\n' "$(basename "$1")" "${2:-body}" > "$1/SKILL.md"; }
as() { "$BIN" "$@" >"$WORK/out" 2>&1; }

echo "init imports skills from every installed agent"
machine m1
mkdir -p ~/.claude ~/.cursor ~/.codex
skill ~/.claude/skills/alpha
skill ~/.cursor/skills/beta
skill ~/.agents/skills/gamma
mkdir -p ~/.claude/skills/synced/x && skill ~/.claude/skills/synced/x/inner
as init
R="$HOME/skills/skills"
check "alpha imported"            test -f "$R/alpha/SKILL.md"
check "beta imported"             test -f "$R/beta/SKILL.md"
check "gamma imported"            test -f "$R/gamma/SKILL.md"
check "synced/ ignored"           test ! -e "$R/synced"
for d in ~/.claude/skills ~/.cursor/skills ~/.agents/skills; do
  for s in alpha beta gamma; do check "$s linked in ${d#$HOME/}" is_link_to "$d/$s" "$R/$s"; done
done
check "gemini not linked (not installed)" test ! -e ~/.gemini/skills
check "initial commit made"       git -C ~/skills log --oneline -1

echo "link is idempotent"
as link
check "no changes on second link" bash -c "! grep -q '  + ' '$WORK/out'"

echo "a differing local copy is backed up, never lost"
rm ~/.cursor/skills/alpha; skill ~/.cursor/skills/alpha "local edit"
as save
check "warned about the difference" grep -q "alpha.*differs" "$WORK/out"
check "repo copy kept"            bash -c "! grep -q 'local edit' '$R/alpha/SKILL.md'"
check "local copy backed up"      bash -c "grep -rq 'local edit' ~/.agent-skills-backup"
check "replaced by link"          is_link_to ~/.cursor/skills/alpha "$R/alpha"

echo "add takes a local copy into the repo"
skill "$WORK/elsewhere/alpha" "newer alpha"
as add "$WORK/elsewhere/alpha"
check "repo now has the new copy" grep -q "newer alpha" "$R/alpha/SKILL.md"

echo "agents set limits the links and removes the others"
as agents set claude-code
check "still linked for claude"   is_link_to ~/.claude/skills/beta "$R/beta"
as link
check "cursor links removed"      test ! -e ~/.cursor/skills/beta
check "claude links kept"         is_link_to ~/.claude/skills/beta "$R/beta"
as agents auto; as link
check "auto brings cursor back"   is_link_to ~/.cursor/skills/beta "$R/beta"

echo "agents list shows detection"
as agents
check "claude-code listed"        grep -q "claude-code" "$WORK/out"

echo "links.txt links skills from other repos"
skill "$WORK/other-repo/ext"
echo "ext  $WORK/other-repo/ext" >> ~/skills/links.txt
echo "missing  ~/nope" >> ~/skills/links.txt
as link
check "external skill linked"     is_link_to ~/.claude/skills/ext "$WORK/other-repo/ext"
check "missing path warned"       grep -q "missing.*not found" "$WORK/out"

echo "two machines share one remote"
git init -q --bare "$WORK/remote.git"
git -C ~/skills remote add origin "$WORK/remote.git"
git -C ~/skills push -q -u origin HEAD 2>/dev/null
as save
machine m2
mkdir -p ~/.claude
as clone "$WORK/remote.git"
R2="$HOME/skills/skills"
check "m2 clone links beta"       is_link_to ~/.claude/skills/beta "$R2/beta"

machine m1
skill ~/.claude/skills/delta
as save "add delta"
check "m1 pushed"                 grep -q pushed "$WORK/out"
machine m2
as sync
check "m2 got delta"              is_link_to ~/.claude/skills/delta "$R2/delta"

machine m1
as remove beta; as save "drop beta"
machine m2
as sync
check "m2 dropped beta link"      test ! -e ~/.claude/skills/beta

echo "unlink removes only our links"
skill ~/.claude/skills/mine-only
as unlink
check "repo links gone"           test ! -e ~/.claude/skills/delta
check "real folders untouched"    test -f ~/.claude/skills/mine-only/SKILL.md
check "skills still in repo"      test -f "$R2/delta/SKILL.md"

echo "helpful errors"
machine m3
as status; check "no repo → explains init/clone" grep -q "agent-skills init" "$WORK/out"
as version; check "version prints"  grep -q "agent-skills " "$WORK/out"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
