#!/usr/bin/env bash
# Vendor Matt Pocock's skills (github.com/mattpocock/skills, MIT) into
# skills/ as "andrew" skills, for every agent on every machine.
#
#   vendor/andrew-skills/update.sh [git-ref]     # default: main
#
# Copies the core skills listed in upstream's .claude-plugin/plugin.json
# into skills/<name>/, applies the renames below, records the
# upstream commit in UPSTREAM and the vendored names in SKILLS. Skills not
# vendored by this script (e.g. `handoff`, and names in EXCLUDE) are never
# touched.
# Review with `git diff` before committing; run ./install.sh to link new skills.
# Needs Linux (bash 4+, GNU sed) and jq; it's for maintaining the repo, not
# for installing it.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
dest="$repo/skills"
ref="${1:-main}"
upstream_url="https://github.com/mattpocock/skills.git"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git clone --quiet --filter=blob:none "$upstream_url" "$tmp/src"
git -C "$tmp/src" checkout --quiet "$ref"
commit="$(git -C "$tmp/src" rev-parse HEAD)"

# Upstream name -> our name (directories).
rename_dir() {
  case "$1" in
    ask-matt) echo ask-andrew ;;
    setup-matt-pocock-skills) echo setup-andrew-skills ;;
    *) echo "$1" ;;
  esac
}
rename_text() {
  sed -i \
    -e 's/setup-matt-pocock-skills/setup-andrew-skills/g' \
    -e "s/Setup Matt Pocock's Skills/Setup Andrew's Skills/g" \
    -e 's/Setup Matt Pocock Skills/Setup Andrew Skills/g' \
    -e 's/\bask-matt\b/ask-andrew/g' \
    -e 's/\bAsk Matt\b/Ask Andrew/g' \
    -e 's/Label in mattpocock\/skills/Canonical label/g' \
    "$@"
}

# Upstream skills we don't vendor because our own skill of the same name
# replaces them (handoff: ours hands off through the repo, across machines).
EXCLUDE=(handoff)

# Remove what the previous run vendored, so upstream deletions/renames apply.
if [[ -f $here/SKILLS ]]; then
  while read -r name; do
    [[ -n $name && $name != */* && $name != .* ]] || continue
    rm -rf "${dest:?}/$name"
  done <"$here/SKILLS"
fi

mkdir -p "$dest"
: >"$here/SKILLS.new"
while read -r path; do
  src="$tmp/src/${path#./}"
  [[ -f $src/SKILL.md ]] || { echo "skip (no SKILL.md): $path" >&2; continue; }
  name="$(rename_dir "$(basename "$path")")"
  [[ " ${EXCLUDE[*]} " == *" $name "* ]] && continue
  if [[ -e $dest/$name ]]; then
    echo "error: $dest/$name exists and isn't vendored; refusing to overwrite" >&2
    exit 1
  fi
  cp -r "$src" "$dest/$name"
  echo "$name" >>"$here/SKILLS.new"
done < <(jq -r '.skills[]' "$tmp/src/.claude-plugin/plugin.json")

mapfile -t files < <(while read -r n; do find "$dest/$n" -type f; done <"$here/SKILLS.new")
rename_text "${files[@]}"

sort -o "$here/SKILLS" "$here/SKILLS.new" && rm "$here/SKILLS.new"
cp "$tmp/src/LICENSE" "$here/LICENSE"
printf '%s\n%s\n' "$upstream_url" "$commit" >"$here/UPSTREAM"

leftover="$(cd "$dest" && grep -rln -i 'ask-matt\|matt-pocock\|Matt Pocock' $(cat "$here/SKILLS") || true)"
[[ -z $leftover ]] || { echo "warning: unrenamed references in:" >&2; echo "$leftover" >&2; }

echo "Vendored $(wc -l <"$here/SKILLS") skills from ${commit:0:7}. Review: git -C '$repo' diff --stat"
