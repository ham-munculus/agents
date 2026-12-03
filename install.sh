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
#   ~/.gemini/config/skills      -> ~/.agents/skills          (Antigravity;
#                                   per skill if it's a real folder)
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

# realdir <dir>: <dir> with every symlink resolved (portable `realpath`).
realdir() { (cd "$1" && pwd -P); }

# link_skills <dir> <from> [skip]: link each skill as <dir>/<name> ->
# <from>/<name>, except names in the space-separated skip list, then drop
# dangling links into <from> (skills removed from this repo). Links of other
# tools, broken or not, are left alone. Does nothing if <dir> is <from>
# itself (e.g. ~/.claude/skills linked to ~/.agents/skills): each skill would
# become a link to itself.
link_skills() {
  local dir="$1" from="$2" skip="${3:-}" skill name l
  [[ $(realdir "$dir") == $(realdir "$from") ]] && return 0
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    [[ " $skip " == *" $name "* ]] && continue
    link "$from/$name" "$dir/$name"
  done
  for l in "$dir"/*; do
    if [[ -L $l && ! -e $l && $(readlink "$l") == "$from/"* ]]; then rm "$l"; fi
  done
}

# A Stow-folded ~/.agents (a link into some other checkout) would make every
# link below land inside that checkout; stop instead.
if [[ -L $agents ]]; then
  echo "error: ~/.agents is a symlink ($(readlink "$agents")); replace it with a real folder and re-run" >&2
  exit 1
fi
mkdir -p "$agents/skills"
link "$repo/AGENTS.md" "$agents/AGENTS.md"
link_skills "$agents/skills" "$repo/skills"

if [[ -d $HOME/.claude ]]; then
  mkdir -p "$HOME/.claude/skills"
  link_skills "$HOME/.claude/skills" "$agents/skills" "${CLAUDE_SKIP[*]-}"
  link "$repo/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
fi

for rel in .codex/AGENTS.md .config/opencode/AGENTS.md; do
  [[ -d $HOME/$(dirname "$rel") ]] && link "$agents/AGENTS.md" "$HOME/$rel"
done

# Antigravity doesn't read ~/.agents, and neither it nor T3 Code expands ~ in
# skills.json, so link its folders directly. T3 Code gives each Antigravity
# provider its own GEMINI_HOME; link those too so they apply without a restart.
# Omarchy creates ~/.gemini/config/skills as a real folder of its own skill
# links; then link each skill into it instead, like ~/.claude/skills.
if [[ -d $HOME/.gemini ]]; then
  mkdir -p "$HOME/.gemini/config"
  gemini_skills="$HOME/.gemini/config/skills"
  if [[ -d $gemini_skills && ! -L $gemini_skills ]]; then
    link_skills "$gemini_skills" "$agents/skills"
  else
    link "$agents/skills" "$gemini_skills"
  fi
  link "$agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
  for provider in "$HOME"/.t3/userdata/providers/antigravity/*; do
    [[ -d $provider/config ]] || continue
    link "$HOME/.gemini/config/skills" "$provider/config/skills"
    link "$HOME/.gemini/GEMINI.md" "$provider/GEMINI.md"
  done
fi

echo "Linked $(find "$repo/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') skills from ${repo/#$HOME/\~}."
