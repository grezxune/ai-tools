![Grez Studios ai-tools: rules and skills for Claude Code and Codex](assets/banner.png)

# ai-tools

How our coding agents behave at Grez Studios. One set of files serves both Claude Code and Codex: the global rules every session loads, and the skills that help an agent write, review, and route its work. It is built to stay small. About 450 tokens sit in context when a session starts, and everything else loads when a task needs it.

How Grez Studios builds apps lives in a separate repo, [grez-standards](https://github.com/grezxune/grez-standards): the default stack, the rules every project carries in its own `AGENTS.md`, and the skills that apply them. The line between the two is simple. A rule a developer would follow without an agent goes there. A rule about how an agent works goes here.

Install the whole setup, or copy a single skill folder.

## How it stays small

An agent pays for every line it loads at startup on every turn, in every repo, whether or not the line applies. So each piece of guidance lives at the cheapest tier that still works.

| Tier | What it holds | Cost at rest |
|---|---|---|
| Always loaded | [`rules/AGENTS.md`](rules/AGENTS.md): writing, quality, AWS, and git rules, 20 lines | about 290 tokens |
| Loaded on demand | Four skills. The agent sees one description line for each and reads the body when a task matches | about 150 tokens for all four |
| Loaded when typed | Two skills that run only when you call them, such as `/retro` | none |

Token counts are estimates at four characters per token.

Rules for one kind of repo live in that repo. A web app carries its own `AGENTS.md`, so its stack rules never load in a session about taxes or a 3D print.

## What's inside

### Rules

[`rules/AGENTS.md`](rules/AGENTS.md) is the global file. It says:

- A repo's own `AGENTS.md` wins, and a repo with none gets the `standards` skill from grez-standards before app code.
- How to write prose a person will read.
- When a change would leave an app below the quality bar, say so before finishing.
- AWS changes go through `aws-kit`. AWS's own skills and MCP server are for reading.
- Git rules come from the repo, or from the `standards` skill. A merged branch and its worktree get deleted.

### Skills

| Skill | What it does | Loads | Source |
|---|---|---|---|
| [`pr`](skills/pr/SKILL.md) | Writes a PR body that is fast to review | On its own | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`retro`](skills/retro/SKILL.md) | Reviews a coding session and proposes fixes to the agent's environment | `/retro` | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`writing-for-agents`](skills/writing-for-agents/SKILL.md) | Reference for writing skills and rules files | On its own | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`unslop`](skills/unslop/SKILL.md) | Removes AI tells from a piece of writing | `/unslop` | [pstack](https://github.com/cursor/plugins/tree/main/pstack) |
| [`frontend-design`](skills/frontend-design/SKILL.md) | Guidance for distinctive visual design | On its own | [claude-plugins-official](https://github.com/anthropics/claude-plugins-official) |
| [`aws-kit`](skills/aws-kit/SKILL.md) | Creates AWS accounts and deploys any AWS resource for a project through the aws-kit CLI | On its own | [aws-kit](https://github.com/grezxune/aws-kit) |

"On its own" means the agent decides from the description. A slash name means the skill runs only when you type it. In Codex the prefix is `$`, as in `$retro`, and `unslop` can also load on its own there because upstream ships no Codex policy file.

## Install

You need git and bash. Tested on macOS.

```bash
git clone https://github.com/grezxune/ai-tools.git ~/ai-tools
~/ai-tools/scripts/install.sh
```

`install.sh` makes these links, so an edit in the clone takes effect in the next session:

| Link | Points to | Read by |
|---|---|---|
| `~/.claude/CLAUDE.md` | `rules/AGENTS.md` | Claude Code |
| `~/.codex/AGENTS.md` | `rules/AGENTS.md` | Codex |
| `~/.claude/skills/<skill>` | `skills/<skill>` | Claude Code |
| `~/.agents/skills` | `~/.claude/skills` | Codex |

It also adds a session start hook to `~/.claude/settings.json` and `~/.codex/hooks.json`, once, with `jq`. The hook runs `grez here --hook` from [grez-standards](https://github.com/grezxune/grez-standards) in the folder a session starts in. When that repo's branch is behind its upstream, or its shared rules are behind the current ones, the agent starts with a note to update it. Without `grez`, the hook does nothing.

`~/.claude/skills` is a real folder. Each skill is linked into it on its own, so skills from [grez-standards](https://github.com/grezxune/grez-standards), from other repos, and from tools such as the AWS Agent Toolkit and the Sentry CLI sit beside them. Codex reads the same folder through the `~/.agents/skills` link.

The script is safe to re-run. If a real file or folder already sits at one of those paths, it is moved to `<name>.bak.<timestamp>` first. A link it made for a skill this repo no longer has is removed. To copy one skill instead:

```bash
cp -R ~/ai-tools/skills/pr ~/.claude/skills/
```

To uninstall, delete the links.

## Update the vendored skills

Every skill here comes from another repo. [`skills/SOURCES`](skills/SOURCES) lists each one with its upstream repo, path, and pinned commit.

```bash
scripts/update-skills.sh
git diff skills
```

The script replaces those folders with upstream HEAD and rewrites the pins. It commits nothing. Read the diff before you commit, because a skill is instructions an agent will follow. Vendored folders match upstream byte for byte, so local changes belong in another skill.

## Make it yours

The rules are written in first person because they are one person's instructions to their agents. Fork the repo and change them. The one line that names `standards` points at grez-standards, so delete it if you don't use that repo.

- Put a rule in `rules/AGENTS.md` only when it applies in every repo you open.
- Write a skill description as a trigger: what the skill is, then the cases that should load it. That line is the only part that costs context at rest.
- For a skill you only run by hand, set both switches. The first is read by Claude Code and the second by Codex.

```yaml
# SKILL.md frontmatter
disable-model-invocation: true
```

```yaml
# agents/openai.yaml
policy:
  allow_implicit_invocation: false
```

[`writing-for-agents`](skills/writing-for-agents/SKILL.md) covers the rest, and [`AGENTS.md`](AGENTS.md) has the rules for working on this repo.

## Layout

```
rules/AGENTS.md            global rules, linked as CLAUDE.md and AGENTS.md
skills/                    one folder per skill
skills/SOURCES             upstream repo, path, and pin for each vendored skill
scripts/install.sh         links everything into your home directory
scripts/update-skills.sh   re-pulls the vendored skills
licenses/                  license texts for the vendored skills
assets/                    README images
AGENTS.md                  rules for working on this repo
```

## Credits and license

Our own files are MIT licensed. See [LICENSE](LICENSE).

The skills listed in [`skills/SOURCES`](skills/SOURCES) come from other projects and keep their upstream licenses:

| Skill | Author | License |
|---|---|---|
| `pr`, `retro`, `writing-for-agents` | [Matt Pocock](https://github.com/mattpocock/skills) | MIT, [licenses/mattpocock-skills.txt](licenses/mattpocock-skills.txt) |
| `unslop` | [Lauren Tan](https://github.com/cursor/plugins/tree/main/pstack), from pstack | MIT, [licenses/pstack.txt](licenses/pstack.txt) |
| `frontend-design` | [Anthropic](https://github.com/anthropics/claude-plugins-official) | Apache-2.0, [skills/frontend-design/LICENSE.txt](skills/frontend-design/LICENSE.txt) |
| `aws-kit` | Grez Studios, from [aws-kit](https://github.com/grezxune/aws-kit) | MIT, the same as this repo |

`pr` builds on Dex Horthy's `show-me` skill, credited in [skills/pr/CREDITS.md](skills/pr/CREDITS.md).
