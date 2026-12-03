#!/usr/bin/env bash
# Link this repo's global agent rules and skills into $HOME, for every agent.
# Safe to re-run: it only creates or replaces symlinks, and leaves real files
# and folders alone (with a warning).
#
#   ~/.agents/AGENTS.md          -> AGENTS.md   (Codex, OpenCode, Amp, ...)
#   ~/.agents/skills/<name>      -> skills/<name>
#   ~/.claude/skills/<name>      -> ~/.agents/skills/<name>   (Claude Code)
#   ~/.claude/CLAUDE.md          -> CLAUDE.md   (imports ~/.agents/AGENTS.md)
#   ~/.codex/AGENTS.md, ~/.config/opencode/AGENTS.md -> ~/.agents/AGENTS.md
#   ~/.gemini/config/skills      -> ~/.agents/skills          (Antigravity)
#   ~/.gemini/GEMINI.md          -> ~/.agents/AGENTS.md
#
# Each agent's folder is only touched if it already exists (except ~/.agents),
# so installing an agent later just means re-running this script.
# Not ~/.codex/skills: Codex reads ~/.agents/skills already and would list
# every skill twice.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
agents="$HOME/.agents"

# Skill names not to link for Claude Code (e.g. to keep a Claude built-in of
# the same name). Empty: the vendored code-review replaces Claude's own.
CLAUDE_SKIP=()

# link <target> <link>: point <link> at <target> unless a real file is there.
link() {
  local target="$1" path="$2"
  if [[ -L $path || ! -e $path ]]; then
    ln -sfn "$target" "$path"
  else
    echo "skip ${path/#$HOME/\~}: a real file or folder is in the way" >&2
  fi
}

# prune <dir>: drop dangling links in <dir> to skills that no longer exist.
# Only touches links into a skills folder, so other tools' links stay.
prune() {
  local l
  for l in "$1"/*; do
    [[ -L $l && ! -e $l && $(readlink "$l") == */skills/* ]] && rm "$l"
  done
  return 0
}

mkdir -p "$agents/skills"
link "$repo/AGENTS.md" "$agents/AGENTS.md"
for skill in "$repo"/skills/*/; do
  name="$(basename "$skill")"
  link "$repo/skills/$name" "$agents/skills/$name"
done
prune "$agents/skills"

if [[ -d $HOME/.claude ]]; then
  mkdir -p "$HOME/.claude/skills"
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    [[ " ${CLAUDE_SKIP[*]} " == *" $name "* ]] && continue
    link "$agents/skills/$name" "$HOME/.claude/skills/$name"
  done
  prune "$HOME/.claude/skills"
  link "$repo/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
fi

for rel in .codex/AGENTS.md .config/opencode/AGENTS.md; do
  [[ -d $HOME/$(dirname "$rel") ]] && link "$agents/AGENTS.md" "$HOME/$rel"
done

# Antigravity doesn't read ~/.agents, and neither it nor T3 Code expands ~ in
# skills.json, so link its folders directly. T3 Code gives each Antigravity
# provider its own GEMINI_HOME; link those too so they apply without a restart.
if [[ -d $HOME/.gemini ]]; then
  mkdir -p "$HOME/.gemini/config"
  link "$agents/skills" "$HOME/.gemini/config/skills"
  link "$agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
  for provider in "$HOME"/.t3/userdata/providers/antigravity/*; do
    [[ -d $provider/config ]] || continue
    link "$HOME/.gemini/config/skills" "$provider/config/skills"
    link "$HOME/.gemini/GEMINI.md" "$provider/GEMINI.md"
  done
fi

echo "Linked $(find "$repo/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') skills from ${repo/#$HOME/\~}."
