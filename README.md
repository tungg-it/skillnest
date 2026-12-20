# agent-skills

**Your skills, in your own git repo, linked into every coding agent you use.**

You collect [skills](https://agentskills.io) — `SKILL.md` folders — for Claude Code, Codex, Cursor, Gemini CLI and friends. Then you get a second laptop, or start using a second agent, and they are all in the wrong place. `agent-skills` keeps one copy in a git repo you own and symlinks it into every agent's skills folder, on every machine.

```text
                 ~/skills  (your git repo)
                     │
      ┌──────────────┼───────────────┬──────────────────┐
~/.claude/skills  ~/.agents/skills  ~/.cursor/skills  ~/.gemini/skills ...
  Claude Code     Codex, Cline…     Cursor            Gemini CLI
```

- **Two-way sync.** `save` collects skills you installed or wrote on this machine and pushes them. `sync` pulls them on the others.
- **Every agent at once.** 50+ agents built in; the ones installed on the machine are found automatically.
- **Edit in place.** The agent's skill folder *is* the repo (a symlink), so editing a skill there is editing it in git.
- **Never loses work.** Anything in the way is moved to `~/.agent-skills-backup/`, not deleted.
- **Just bash + git.** No Node, no daemon. Works with the bash 3.2 that ships with macOS, and on Linux.

How it differs from [`npx skills`](https://github.com/vercel-labs/skills): that tool *installs* skills from other people's repos. `agent-skills` *keeps your own collection in sync* across machines and agents. They work well together — install with `npx skills add …`, then `agent-skills save`.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/tungg-it/agent-skills/main/install.sh | bash
```

This clones the tool into `~/.local/share/agent-skills` and links `~/.local/bin/agent-skills`. Update later with `agent-skills self-update`.

## Quick start

**First machine** — gather the skills you already have into a repo:

```bash
agent-skills init                        # creates ~/skills, imports, links, commits
gh repo create my-skills --private --source ~/skills --push
```

**Every other machine:**

```bash
agent-skills clone https://github.com/<you>/my-skills
```

**Day to day:**

```bash
agent-skills save "add tdd skill"        # new/edited skills → git
agent-skills sync                        # git → this machine
agent-skills status
```

## Commands

| Command | What it does |
|---|---|
| `init [dir]` | Create a skills repo (default `~/skills`) from the skills already on this machine |
| `clone <url> [dir]` | Clone your skills repo and link everything |
| `use <dir>` | Point at a skills repo you already have |
| `sync` | Pull, link new skills, remove links to deleted ones, install missing plugins |
| `save [message]` | Import new local skills, update `plugins.txt`, commit, pull, push |
| `status` | Per folder: what is linked, what exists only on this machine; git state |
| `agents` | List supported agents and which are linked |
| `agents set claude-code,codex` | Only link into these agents (`agents auto` = every installed one) |
| `link` / `unlink` | Recreate / remove every link (your skills stay in the repo) |
| `add <dir>...` | Put a skill folder into the repo, replacing the repo copy |
| `remove <name>...` | Take a skill out of the repo (a backup is kept) |
| `plugins` | Install the Claude Code plugins listed in `plugins.txt` |
| `self-update` | Update agent-skills |

## Your skills repo

```text
~/skills/
├── skills/          one folder per skill, each with a SKILL.md
├── links.txt        skills living in another repo on this machine — linked, not copied
├── ignore.txt       folder names `save` never imports (e.g. Claude's `synced`)
└── plugins.txt      Claude Code plugins, written by `save`, installed by `sync`
```

`links.txt` is handy when you develop a skill inside its own project:

```text
# <name>      <path>
my-tool       ~/code/my-tool/skill
```

Machines without that path just skip it.

Keep the repo **private** if it contains skills written by others: many skills have no license that allows redistribution.

## How it works

For every agent that is installed (its home folder exists), each `skills/<name>` gets a symlink at `<agent skills dir>/<name>`. Several agents read the same folder (`~/.agents/skills`), so it is linked once.

When something already sits where a link should go:

- the same content → replaced by the link;
- different content → moved to `~/.agent-skills-backup/<time>/…`, then linked;
- `save` imports real folders it finds that the repo doesn't have yet; if the repo already has a different copy, it warns and keeps the repo's (`add <dir>` takes the local one).

Settings live in `~/.config/agent-skills/config` (`repo=…`, `agents=auto|id,id`). Environment overrides: `AGENT_SKILLS_REPO`, `AGENT_SKILLS_TARGETS` (space-separated folders), `AGENT_SKILLS_BACKUP`, `NO_COLOR`.

## Supported agents

Detection and folders come from [`agents.tsv`](agents.tsv). Missing an agent or a path changed? It's one line — PRs welcome.

| Agent | id | Skills folder |
|---|---|---|
| Claude Code | `claude-code` | `$CLAUDE/skills` |
| Codex | `codex` | `~/.agents/skills` |
| Cursor | `cursor` | `~/.cursor/skills` |
| Gemini CLI | `gemini-cli` | `~/.gemini/skills` |
| GitHub Copilot | `github-copilot` | `~/.copilot/skills` |
| OpenCode | `opencode` | `$XDG/opencode/skills` |
| Amp | `amp` | `$XDG/agents/skills` |
| Windsurf | `windsurf` | `~/.codeium/windsurf/skills` |
| Cline | `cline` | `~/.agents/skills` |
| Roo Code | `roo` | `~/.roo/skills` |
| Kilo Code | `kilo` | `~/.kilo/skills` |
| Droid (Factory) | `droid` | `~/.factory/skills` |
| Goose | `goose` | `$XDG/goose/skills` |
| Pi | `pi` | `~/.agents/skills` |
| Warp | `warp` | `~/.agents/skills` |
| Zed | `zed` | `~/.agents/skills` |
| Kiro CLI | `kiro-cli` | `~/.kiro/skills` |
| Junie | `junie` | `~/.junie/skills` |
| Augment | `augment` | `~/.augment/skills` |
| Continue | `continue` | `~/.continue/skills` |
| Trae | `trae` | `~/.trae/skills` |
| Trae CN | `trae-cn` | `~/.trae-cn/skills` |
| Qwen Code | `qwen-code` | `~/.qwen/skills` |
| Kimi Code CLI | `kimi-code-cli` | `~/.agents/skills` |
| Antigravity | `antigravity` | `~/.gemini/antigravity/skills` |
| Crush | `crush` | `$XDG/crush/skills` |
| OpenHands | `openhands` | `~/.openhands/skills` |
| Devin for Terminal | `devin` | `$XDG/devin/skills` |
| Grok Build | `grok` | `~/.grok/skills` |
| Hermes Agent | `hermes-agent` | `~/.hermes/skills` |
| Mistral Vibe | `mistral-vibe` | `~/.vibe/skills` |
| Qoder | `qoder` | `~/.qoder/skills` |
| Lingma | `lingma` | `~/.lingma/skills` |
| CodeBuddy | `codebuddy` | `~/.codebuddy/skills` |
| Command Code | `command-code` | `~/.commandcode/skills` |
| Cortex Code | `cortex` | `~/.snowflake/cortex/skills` |
| Tabnine CLI | `tabnine-cli` | `~/.tabnine/agent/skills` |
| Rovo Dev | `rovodev` | `~/.rovodev/skills` |
| iFlow CLI | `iflow-cli` | `~/.iflow/skills` |
| Firebender | `firebender` | `~/.firebender/skills` |
| ForgeCode | `forgecode` | `~/.forge/skills` |
| AiderDesk | `aider-desk` | `~/.aider-desk/skills` |
| IBM Bob | `bob` | `~/.bob/skills` |
| Deep Agents | `deepagents` | `~/.deepagents/agent/skills` |
| Dexto | `dexto` | `~/.agents/skills` |
| fx | `fx` | `~/.agents/skills` |
| Kode | `kode` | `~/.kode/skills` |
| Mux | `mux` | `~/.mux/skills` |
| Ona | `ona` | `~/.ona/skills` |
| Zencoder | `zencoder` | `~/.zencoder/skills` |
| Neovate | `neovate` | `~/.neovate/skills` |
| Pochi | `pochi` | `~/.pochi/skills` |

## Contributing

```bash
test/run.sh                          # end-to-end tests in a throwaway $HOME
shellcheck -S warning bin/agent-skills install.sh test/run.sh
```

To add an agent, append a line to `agents.tsv` (TAB-separated: id, skills folder, detect paths, name) and add it to the table above.

Windows is not supported yet (symlinks); WSL works.

## License

MIT
