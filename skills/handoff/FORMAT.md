# HANDOFF.md format

Plain Markdown that a person or any agent can read without tools. Under about 80 lines: past that it is carrying history, so cut finished work. Short sentences, facts and decisions rather than narrative, links relative to the repository root.

## Header

```markdown
# Handoff

Read this first when resuming. Rewritten at every handoff (`handoff` skill).

Updated: 2026-11-29 14:40 PST · from laptop · branch `feat/x` at `a1b2c3d`
```

## Sections

Use these headings, in this order. Write "None." under a section that is empty rather than dropping it, so the reader knows it was checked.

### Goal

Two to five lines: what the user is trying to achieve, in their terms, plus the focus they gave for the next session. Standing constraints go here too: approvals required, branches or files not to touch, conventions they insist on. Link the spec, issue or plan instead of summarising it.

### Where things stand

- **Done**: one line per piece, each with its commit hash or PR.
- **In progress**: what is half-done and what remains inside it.
- **Checks**: the last test, build or lint commands actually run, with their result. If none were run, say so.

### Not on the remote

Everything the other machine cannot see, from the outgoing survey: uncommitted work, unpushed commits, stashes, worktrees, and state that never travels (env files, local services, data, installed tools). For each, what it is and what the next session must do about it. Name required secrets by variable or file name only.

### Next steps

A numbered list, most important first. Each step names where to start (a file and the problem in it, or an exact command) in one to three lines.

### Decisions and dead ends

Choices made and the reason, and approaches tried and abandoned with why they failed, so the next session neither reopens settled questions nor repeats failures.

### Open questions

Decisions waiting on the user or someone else, and anything blocked on access.

### Gotchas

Traps a fresh session would hit: slow or flaky commands, tools that must be run a certain way, environment quirks. Only what has actually bitten, or would.

### Suggested skills

Skills the next session should load for this work, if any.
