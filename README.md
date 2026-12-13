![Grez Studios ai-tools: rules and skills for Claude Code and Codex](assets/banner.png)

# ai-tools

The rules and skills our coding agents load at Grez Studios. One set of files serves both Claude Code and Codex, and it is built to stay small: about 1,180 tokens sit in context when a session starts, and everything else loads when a task needs it.

Install the whole setup, or copy a single skill folder.

## How it stays small

An agent pays for every line it loads at startup on every turn, in every repo, whether or not the line applies. So each piece of guidance lives at the cheapest tier that still works.

| Tier | What it holds | Cost at rest |
|---|---|---|
| Always loaded | [`rules/AGENTS.md`](rules/AGENTS.md): writing, quality, UI, domain, AWS, deploy, and git rules, 38 lines | about 680 tokens |
| Loaded on demand | Twelve skills. The agent sees one description line for each and reads the body when a task matches | about 500 tokens for all twelve |
| Loaded when typed | Three skills that run only when you call them, such as `/retro` | none |

Token counts are estimates at four characters per token.

Two more choices keep it that way:

- Rules for one kind of repo live in that repo. A web app carries its own `AGENTS.md`, so its stack rules never load in a session about taxes or a 3D print.
- A skill that backs up a project file says so in its description. `prd` loads "in a repo with no `prds/README.md`", so a repo with its own copy never reads both.

## What's inside

### Rules

[`rules/AGENTS.md`](rules/AGENTS.md) is the global file. It says:

- A repo's own `AGENTS.md` wins.
- How to write prose a person will read.
- Every app holds 9 out of 10 or better on the quality bar.
- Every app's UI is built from its own component library, `/dev/ui` is each component's spec, and every app ships a light and a dark theme.
- A new domain gets an offer to move its DNS to Vercel.
- AWS changes go through `aws-kit`. AWS's own skills and MCP server are for reading.
- Where checks, deploys, and scheduled work run.
- How to commit, and to delete a merged branch and its worktree.

### Skills

| Skill | What it does | Loads | Source |
|---|---|---|---|
| [`standards`](skills/standards/SKILL.md) | Default stack, and the code, UI, and security rules every project carries | When a repo has no `AGENTS.md` | Grez Studios |
| [`new-project`](skills/new-project/SKILL.md) | Interviews you about a new app, recommends a stack and layout for its use cases, and sets up the repo with its own copy of the rules | On its own | Grez Studios |
| [`sync-rules`](skills/sync-rules/SKILL.md) | Copies the shared rules into a repo's `AGENTS.md` and keeps every copy current | On its own | Grez Studios |
| [`audit`](skills/audit/SKILL.md) | Scores an app 1 to 10 in six areas with evidence, then fixes or asks about every area below 9 | On its own | Grez Studios |
| [`prd`](skills/prd/SKILL.md) | PRD template, statuses, and how to build against one | When a repo has no `prds/README.md` | Grez Studios |
| [`convex`](skills/convex/SKILL.md) | Convex schema, query, mutation, and auth patterns | When a repo has no `docs/convex.md` | Grez Studios |
| [`install-banner`](skills/install-banner/SKILL.md) | The install banner pattern for web apps, with a reference build to copy | On its own | Grez Studios |
| [`design-plan`](skills/design-plan/SKILL.md) | The per-project design plan: `DESIGN.md` plus a `design/` folder | When setting a design direction | Grez Studios |
| [`setup-hosting`](skills/setup-hosting/SKILL.md) | GitHub repo, Vercel project, environment variables, production deploy | `/setup-hosting` | Grez Studios |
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

`install.sh` makes five symlinks, so an edit in the clone takes effect in the next session:

| Link | Points to | Read by |
|---|---|---|
| `~/.claude/CLAUDE.md` | `rules/AGENTS.md` | Claude Code |
| `~/.codex/AGENTS.md` | `rules/AGENTS.md` | Codex |
| `~/.claude/skills` | `skills/` | Claude Code |
| `~/.agents/skills` | `skills/` | Codex |
| `~/.local/bin/ai-tools` | `bin/ai-tools` | your shell |

The script is safe to re-run. If a real file or folder already sits at one of those paths, it is moved to `<name>.bak.<timestamp>` first. That means an existing skills folder is set aside, not merged. To keep your own skills, copy single folders instead:

```bash
cp -R ~/ai-tools/skills/prd ~/.claude/skills/
```

Tools that install agent skills into `~/.claude/skills`, such as the AWS Agent Toolkit and the Sentry CLI, write them into this clone's `skills/` through the link. `.gitignore` keeps them out of commits.

To uninstall, delete the five links.

## Each repo carries its own rules

The global file is short because the working rules live in each project. A teammate, a client, or a cloud session with none of this installed still follows them, because they sit in the repo's own `AGENTS.md`.

```
your-app/
├── AGENTS.md          the project's own notes, then the shared rules block
├── CLAUDE.md          one line: @AGENTS.md
├── DESIGN.md          the design plan, 80 lines at most
├── design/            assets, references, mockups, decisions.md
├── prds/README.md     the PRD template
├── docs/convex.md     Convex patterns, when the project uses Convex
└── CHANGELOG.md
```

The shared rules are part files in [`skills/standards/rules/`](skills/standards/rules). [`sync-rules`](skills/sync-rules/SKILL.md) copies the parts a project uses into a marked block of its `AGENTS.md`, word for word:

```bash
skills/sync-rules/sync.sh --parts "quality code security git writing next ui deploy prds" ~/code/your-app
skills/sync-rules/sync.sh ~/code/your-app            # later runs read the parts from the block
skills/sync-rules/sync.sh --check ~/code/grez-studios/*/*   # lists every repo whose block is behind
```

The block's marker carries the rules version from [`VERSION`](VERSION), such as `<!-- BEGIN:ai-tools-rules v1.0.0 quality code ... -->`, so every project shows which rules it has. A run rewrites only the block, so a rule changed here reaches every repo on its next sync, and the project's own rules outside the block stay as they are. A project rule wins over a block rule. When a rule leaves the shared set, [`retired.md`](skills/sync-rules/retired.md) lists it, so the sync skill deletes old copies that predate the block.

A project with the `ui` part also gets [`ui-library.mjs`](skills/standards/lint/ui-library.mjs), copied to its `eslint/` folder. Each app's `eslint.config.mjs` spreads `uiLibrary()` from it, so lint fails any screen that styles itself instead of composing the component library. `--check` names every app whose lint doesn't use it.

### Keeping every repo current

A repo synced once and then forgotten drifts behind. The `ai-tools` command keeps a registry of every project that carries the rules, in `~/.config/ai-tools`, outside this repo, and checks each one against the current version:

```bash
ai-tools discover ~/code --add     # track every repo with the block, here or on a sync branch
ai-tools status --prs              # each project's version, open sync pull request, and last check
ai-tools sync --all --pr           # bring every project current through a pull request
ai-tools audit --all               # check each project against the rules it carries
```

`sync --pr` never touches a project's checkout. It works in a temporary worktree off the remote, commits to the open sync pull request's branch or a new `feature/shared-rules`, pushes, and opens the pull request when none is open, then removes the worktree. `audit` runs [`conform.sh`](skills/audit/conform.sh), the static check of each rule a project carries, in seconds per repo. `audit --deep` also runs the full audit skill through Claude Code, read-only, and saves its report outside the repo.

When the shared rules change, bump `VERSION` in the same commit. `ai-tools version` warns when the rules changed after the last bump, and `ai-tools status --behind` lists every project that needs a sync.

### Authorization

Apps where people hold roles carry the `authorization` part. Code checks a named permission from one catalog, never a role. Every public function goes through gateway builders that declare the action it needs, and a matrix test calls every function as each role. [`skills/convex/authorization.md`](skills/convex/authorization.md) is the reference build in Convex.

### Install banner

Apps that offer to install themselves on the home screen carry the `install` part. It sets when the banner shows, how it backs off, and what the manifest holds, so every app asks the same way. The [`install-banner`](skills/install-banner/SKILL.md) skill is the reference build, and `conform.sh` checks the manifest, the iOS icon, and the captured install event.

### The quality bar

Every app scores 9 or higher out of 10 in six areas: security, reliability, performance, infrastructure, maintainability, and design. [`quality.md`](skills/standards/rules/quality.md) defines the scores, and the sync puts it in every project's block, so every agent in the repo holds the bar on each change and each PRD.

- An area's score comes from its worst open finding, so 9 means nothing worse than low is open. Two audits of the same commit give the same score.
- The overall score is the lowest area, never an average.
- A check nobody can verify counts as medium until someone does.
- An accepted finding goes in the repo's `audits/accepted.md` with a reason and a review date, and stops counting until that date.

The [`audit`](skills/audit/SKILL.md) skill scores a whole app, or one branch before its PR. [`collect.sh`](skills/audit/collect.sh) runs the mechanical checks (typecheck, lint, tests, build, `bun audit`, knip, gitleaks, the rules sync, headers, and Lighthouse), and a rubric per area lists the checks an agent makes by reading the code and the live services.

### The design plan

`DESIGN.md` names each design token and says when to use it. Token values stay in `globals.css` and component specs stay in the component code, so nothing is written down twice and the plan is short enough to read before every UI change. Logos, reference screenshots, and mockups go under `design/`, and each one gets a line in the plan so an agent opens only the file a task needs. The section order follows the [DESIGN.md format](https://github.com/google-labs-code/design.md).

## Update the vendored skills

Six skills come from other repos. [`skills/SOURCES`](skills/SOURCES) lists each one with its upstream repo, path, and pinned commit.

```bash
scripts/update-skills.sh
git diff skills
```

The script replaces those folders with upstream HEAD and rewrites the pins. It commits nothing. Read the diff before you commit, because a skill is instructions an agent will follow. Vendored folders match upstream byte for byte, so local changes belong in another skill.

## Make it yours

The rules are written in first person because they are one person's instructions to their agents. Fork the repo and change them.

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
VERSION                    the shared rules version every synced block names
bin/ai-tools               tracks projects, syncs them by pull request, and audits them
cli/                       the ai-tools commands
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
