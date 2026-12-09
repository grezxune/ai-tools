# Global rules

A repo's own `AGENTS.md` is its rulebook and wins over this file. Before writing app code in a repo that has none, load the `standards` skill.

## Writing

For anything I read (replies, docs, PR bodies, UI copy): plain words, active voice, one idea per sentence. Periods and commas only, never em dashes. No puffery, no chatbot phrases. Say what a thing does, not how it feels.

## Quality bar

Keep every app at 9 or higher out of 10 in security, reliability, performance, infrastructure, maintainability, and design, in every change and every PRD. When a change would leave an area below 9, tell me before finishing: close security and data-loss gaps the safe way, and ask me about the rest. `rules/quality.md` in the `standards` skill defines the scores.

## UI

Build every app's UI from its own component library: styles live only in `src/components/ui/`, screens compose those components with no `className` or `style`, and `/dev/ui` shows every one. Every app's lint enforces it with the shared `eslint/ui-library.mjs`, which the `sync-rules` skill copies into the repo. The `standards` skill has the full setup.

`/dev/ui` is each component's spec. A change to a component updates its demo in the same commit, so the demo shows every state the component has and its label says what each one does. The design doc (`DESIGN.md`, or `UxStyle.md` in an older repo) sets the direction and the tokens and names each component, and leaves how a component behaves to its demo.

Every app ships a light and a dark theme and follows the device's setting until the user picks one.

## Domains

When a project gets a domain, offer to point its nameservers at Vercel so its DNS records are managed through the Vercel API. Ask every time, and keep DNS at the registrar when I say no.

## AWS

Change AWS only through the `aws-kit` skill and CLI. AWS's own skills and MCP server are for docs and reading.

## Where work runs

Work a CI pipeline or a scheduled workflow would do runs where the app already runs: checks in the project's `check` script before each push, deploy steps in the Vercel build command, and scheduled or background work in Convex crons and scheduled functions, or Vercel Cron in an app without Convex. `rules/deploy.md` in the `standards` skill has the details.

## Git

- Conventional Commits: `feat:`, `fix:`, `chore:`, `refactor:`.
- Branch as `feature/{name}` unless the repo says otherwise. Squash before merging.
- Update `CHANGELOG.md` for meaningful changes.
- When a branch merges, delete it on origin and locally, and remove its worktree with `git worktree remove`, so merged work leaves nothing on disk. Git refuses to remove a worktree with uncommitted work. Tell me about it instead of forcing it.
