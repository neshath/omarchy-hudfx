#!/usr/bin/env bash
# HUD FX preflight: structure, manifest, security patterns, then Omarchy's own validator and qmllint.
# usage: tools/preflight.sh [PLUGIN_DIR]   (default: ~/.config/omarchy/plugins/io.github.neshath.hudfx)
set -uo pipefail
export PATH="/usr/lib/qt6/bin:$PATH"   # qmllint and qsb are not on PATH in Omarchy
DIR="${1:-$HOME/.config/omarchy/plugins/io.github.neshath.hudfx}"
fail=0; warn=0
ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$1"; fail=$((fail+1)); }
note() { printf '  \033[33m!\033[0m %s\n' "$1"; warn=$((warn+1)); }
[ -d "$DIR" ] || { echo "no such folder: $DIR"; exit 2; }
cd "$DIR"
echo "== Structure ($DIR)"
for f in manifest.json README.md LICENSE; do [ -f "$f" ] && ok "$f" || bad "missing $f"; done
pv=""; for f in preview.png preview.jpg preview.jpeg preview.webp preview.avif preview.gif; do [ -f "$f" ] && pv="$f"; done
[ -n "$pv" ] && ok "preview image ($pv)" || bad "missing preview.(png|jpg|jpeg|webp|avif|gif)"
links=$(find . -path ./.git -prune -o -type l -print)
[ -z "$links" ] && ok "no symlinks" || bad "symlinks found: $links"

echo "== Manifest"
if command -v jq >/dev/null; then
  if jq empty manifest.json 2>/dev/null; then
    ok "valid JSON"
    for k in schemaVersion id name version kinds entryPoints author description; do
      jq -e "has(\"$k\")" manifest.json >/dev/null && ok "has $k" || bad "manifest lacks $k"
    done
    [ "$(jq -r .schemaVersion manifest.json)" = 1 ] && ok "schemaVersion 1" || bad "schemaVersion must be 1"
    id=$(jq -r .id manifest.json); case "$id" in omarchy.*) bad "id uses reserved omarchy.* namespace";; *.*) ok "id $id";; *) bad "id should be namespaced (io.github.you.name)";; esac
    jq -e 'has("omarchy.clonedFrom") | not' manifest.json >/dev/null && ok "no omarchy.clonedFrom" || bad "remove omarchy.clonedFrom before publishing"
    for kind in $(jq -r '.kinds[]' manifest.json); do
      key=$(echo "$kind" | sed -E 's/-(.)/\U\1/g')
      f=$(jq -r --arg k "$key" '.entryPoints[$k] // empty' manifest.json)
      if [ -z "$f" ]; then bad "kind $kind has no entryPoints.$key"
      elif [[ "$f" = /* || "$f" == *..* ]]; then bad "entry point $f is not a safe relative path"
      elif [ -f "$f" ]; then ok "kind $kind → $f"; else bad "entry file $f missing"; fi
    done
    if jq -e '.kinds | index("bar-widget")' manifest.json >/dev/null; then
      for k in displayName category allowMultiple; do jq -e ".barWidget | has(\"$k\")" manifest.json >/dev/null && ok "barWidget.$k" || bad "barWidget.$k missing"; done
    fi
  else bad "manifest.json is not valid JSON"; fi
else note "jq not installed: manifest checks skipped (sudo pacman -S jq)"; fi

echo "== Security baseline patterns (static)"
files=$(find . -path ./.git -prune -o -type f \( -name '*.sh' -o -name '*.qml' -o -name '*.js' -o -name '*.json' -o -name '*.md' -o -name 'Makefile' \) -print)
chk() { local desc="$1" re="$2"; local hits; hits=$(grep -nE "$re" $files 2>/dev/null | grep -v '/preflight.sh:' | grep -v '^./docs/' || true); [ -z "$hits" ] && ok "$desc" || { bad "$desc"; echo "$hits" | sed 's/^/      /'; }; }
chk "no download-to-shell (curl|wget … | sh)" '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|da)?sh'
chk "no unpinned cargo install --git"         'cargo[[:space:]]+install[[:space:]]+--git[^\n]*$'
chk "no NOPASSWD sudoers rules"               'NOPASSWD'
chk "no /tmp PID files"                       '/tmp/[^[:space:]"]*\.pid'
chk "no sudo in plugin code"                  '(^|[[:space:]"])sudo[[:space:]]'
net=$(grep -nE 'XMLHttpRequest|https?://' $(find . -path ./.git -prune -o -type f \( -name '*.qml' -o -name '*.js' \) -print) 2>/dev/null | grep -vE '^\S+:[0-9]+:\s*//' || true)
[ -z "$net" ] && ok "no network URLs in QML/JS" || { note "URLs in QML/JS (HUD FX should need no network):"; echo "$net" | sed 's/^/      /'; }

echo "== Shaders"
for f in $(find . -path ./.git -prune -o -name '*.frag' -print); do
  if [ ! -f "$f.qsb" ]; then bad "$f.qsb missing (run scripts/compile-shaders.sh)"
  elif [ "$f" -nt "$f.qsb" ]; then note "$f is newer than its .qsb: recompile if you edited it (a fresh clone can also cause this)"
  else ok "$f.qsb present"; fi
done

echo "== Omarchy validator"
if command -v omarchy >/dev/null; then omarchy plugin validate "$DIR" && ok "omarchy plugin validate" || bad "omarchy plugin validate failed"
else note "omarchy CLI not found (run inside Omarchy)"; fi

echo "== qmllint"
if command -v qmllint >/dev/null && [ -n "${OMARCHY_PATH:-}" ]; then
  q=$(find . -path ./.git -prune -o -name '*.qml' -print)
  if [ -n "$q" ]; then qmllint -I "$OMARCHY_PATH/shell" $q && ok "qmllint clean" || bad "qmllint reported problems"; else note "no QML files yet"; fi
else note "qmllint or \$OMARCHY_PATH missing (run inside Omarchy; qmllint ships with qt6-declarative)"; fi

echo; [ $fail -eq 0 ] && printf '\033[32mPREFLIGHT PASSED\033[0m (%d notes)\n' $warn || printf '\033[31mPREFLIGHT FAILED: %d problem(s)\033[0m, %d note(s)\n' $fail $warn
exit $fail
