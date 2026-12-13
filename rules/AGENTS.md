# Global rules

A repo's own `AGENTS.md` is its rulebook and wins over this file. Before writing app code in a repo that has none, load the `standards` skill, which holds how Grez Studios builds apps. When that file has a `grez-standards` block, run `grez here` in the repo before your first change there, and do what it prints.

## Writing

For anything I read (replies, docs, PR bodies, UI copy): plain words, active voice, one idea per sentence. Periods and commas only, never em dashes. No puffery, no chatbot phrases. Say what a thing does, not how it feels.

## Quality bar

Every app holds the quality bar that the `standards` skill defines: 9 or higher out of 10 in each area. When a change would leave an area below 9, tell me before finishing: close security and data-loss gaps the safe way, and ask me about the rest.

## AWS

Change AWS only through the `aws-kit` skill and CLI. AWS's own skills and MCP server are for docs and reading.

## Git

- In a repo with no git rules of its own, follow the `git` part of the `standards` skill.
- When a branch merges, delete it on origin and locally, and remove its worktree with `git worktree remove`, so merged work leaves nothing on disk. Git refuses to remove a worktree with uncommitted work. Tell me about it instead of forcing it.
