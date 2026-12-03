# agents

My global rules and skills for coding agents (Claude Code, Codex, OpenCode,
Amp, Antigravity, ...), in one place, linked into every machine I use.

- `AGENTS.md`: global rules every agent reads (a repo's own `AGENTS.md` /
  `CLAUDE.md` overrides them).
- `CLAUDE.md`: imports `AGENTS.md` for Claude Code.
- `skills/<name>/SKILL.md`: skills in the open
  [Agent Skills](https://agentskills.io) format.
- `vendor/andrew-skills/`: the updater for skills vendored from
  [mattpocock/skills](https://github.com/mattpocock/skills).

## Install

Needs `git` and `bash`. Works on Linux, macOS and WSL.

```bash
git clone https://github.com/ham-munculus/agents.git ~/src/agents   # any path
~/src/agents/install.sh
```

`install.sh` only creates symlinks, so the clone must stay where it is.
Re-run it after pulling (to link new skills, drop removed ones) or after
installing another agent. It never overwrites a real file or folder; it
prints `skip ...` instead, so you can merge that file in by hand.

| Link | Read by |
|---|---|
| `~/.agents/AGENTS.md`, `~/.agents/skills/<name>` | Codex, OpenCode, Amp, other Agent Skills agents |
| `~/.claude/skills/<name>`, `~/.claude/CLAUDE.md` | Claude Code |
| `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md` | Codex, OpenCode |
| `~/.gemini/config/skills`, `~/.gemini/GEMINI.md` | Antigravity (and T3 Code's Antigravity providers) |

If `~/.gemini/config/skills` is already a real folder (Omarchy creates one
for its own skills), each skill is linked into it instead, keeping what's
there.

Agent folders other than `~/.agents` are only touched if they exist.
`~/.codex/skills` isn't used: Codex reads `~/.agents/skills` too and would
list every skill twice. Skills you install another way (other links or
folders in `~/.agents/skills`) are left alone.

On Windows, install inside WSL. Agents running natively on Windows read
`%USERPROFILE%`, not the WSL home, and aren't covered.

## Update

```bash
git -C ~/src/agents pull --ff-only && ~/src/agents/install.sh
```

Or, as a `skillsync` command, in `~/.bashrc` / `~/.zshrc` (my dotfiles
define the same one):

```bash
skillsync() { git -C ~/src/agents pull --ff-only && ~/src/agents/install.sh; }
```

## Skills

Everything in `skills/` is linked for every agent. Write skills
agent-neutral: plain Markdown, frontmatter with only `name` and
`description` unless a field is needed.

- `handoff`: hand off active project work through a `HANDOFF.md` in the
  project's `docs/ai/` or `docs/`, committed and pushed so another agent or
  machine picks it up. Replaces upstream's `handoff`.
- **Andrew skills**: Matt Pocock's core skills, minus `handoff`
  ([mattpocock/skills](https://github.com/mattpocock/skills), MIT, see
  `vendor/andrew-skills/LICENSE`), with `ask-matt` renamed to `ask-andrew`
  and `setup-matt-pocock-skills` to `setup-andrew-skills`. Don't hand-edit
  them: the updater overwrites them. To customize one, copy it under a new
  name. Update:
  ```bash
  vendor/andrew-skills/update.sh     # or: update.sh <commit/tag>
  git diff --stat && ./install.sh    # review, then link new skills
  ```
  `vendor/andrew-skills/UPSTREAM` pins the commit, `SKILLS` lists the
  folders the script owns. The updater needs Linux (bash
  4+, GNU sed) and `jq`.

## License

MIT (see `LICENSE`). The vendored Andrew skills keep their own MIT license
in `vendor/andrew-skills/LICENSE`.
