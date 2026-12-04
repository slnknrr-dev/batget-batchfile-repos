#!/usr/bin/env bash
# CI of one banix package, run from the root of its checkout on a Windows runner (Git Bash).
# 1. check the record in README.md (and README_RU.md), line ends, and depends against the code
# 2. install what the code calls with batget, place the code into a fresh banix root
# 3. build every command with bac, run --help (or /?) on the modular and the built command
# 4. on a push to main: release v<version> if it does not exist, then signal the index
# Outside GitHub Actions it stops after step 3.
set -euo pipefail

PKG=$PWD
OWNER=slnknrr-dev
INDEX=batget-batchfile-repos
BANIX_TAG=${BANIX_TAG:-v0.1.0}
BAC_TAG=${BAC_TAG:-v0.1.0}
WORK=${RUNNER_TEMP:-${TMPDIR:-/tmp}}/banix
ROOT=$WORK/root
OUT=$WORK/out
rm -rf "$WORK"; mkdir -p "$ROOT" "$OUT"

fail() { echo "::error::$*"; exit 1; }
win() { cygpath -w "$1"; }
run() { cmd //d //c "$*" </dev/null; }   # run a batch command line through cmd

table() { tr -d '\r' < "$1" | awk '/^\| field \| value \|/ { t = 1 } t && /^\|/ { print; next } t { exit }'; }
field() {
  table "$2" | awk -F'|' -v k="$1" '{ gsub(/^ +| +$/, "", $2); if ($2 == k) { v = $3; gsub(/^ +| +$/, "", v); gsub(/`|\[\]|\[|\]/, "", v); print v; exit } }'
}

# --- 1. record ---
[ -f README.md ] || fail "README.md is missing"
ID=$(tr -d '\r' < README.md | sed -n '1s/^# //p')
KIND=$(field kind README.md); VERSION=$(field version README.md)
BINS=$(field bin README.md); DEPS=$(field depends README.md); SHIM=$(field shim README.md)
echo "package: $ID $VERSION ($KIND)"
[[ "$ID" =~ ^[a-z][a-z0-9-]{0,31}$ ]] || fail "the heading of README.md is not a package id: '$ID'"
[ -n "$KIND" ] || fail "README.md has no kind"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version '$VERSION' is not major.minor.patch"
if table README.md | grep -n '[()%!^&<>"]'; then fail "a field value contains one of ( ) % ! ^ & < > \""; fi
if [ -f README_RU.md ]; then
  diff <(table README.md) <(table README_RU.md) || fail "the field table of README_RU.md differs from README.md"
fi

for f in $(git ls-files '*.cmd' '*.bat' '*.ps1'); do
  if ! perl -ne '$b = 1 unless /\r\n\z/; END { exit($b ? 1 : 0) }' "$f"; then fail "$f has lines without CRLF; batch needs CRLF (.gitattributes: -text)"; fi
done

USED=$(git ls-files 'bin/*.cmd' 'lib/*.cmd' | xargs -r cat | grep -o '\.balib\\[a-z0-9-]*\\' | sed 's/^\.balib\\//; s/\\$//' | sort -u | grep -vx "$ID" || true)
USED=$(echo $USED)
echo "code calls: ${USED:-nothing}"
if [ "$KIND" = cli ] || [ "$KIND" = lib ]; then
  for u in $USED; do [[ " $DEPS " == *" $u "* ]] || fail "the code calls $u, but depends does not list it"; done
  for d in $DEPS; do [[ " $USED " == *" $d "* ]] || fail "depends lists $d, but the code never calls it"; done
fi
case "$KIND" in
  cli|system) for b in $BINS; do [ -f "bin/$b.cmd" ] || fail "bin lists $b, but bin/$b.cmd is missing"; done
    for f in $(field src README.md); do [ -f "src/$f" ] || fail "src lists $f, but src/$f is missing"; done ;;
  lib) for l in $(field lib README.md); do [ -f "lib/$l.cmd" ] || fail "lib lists $l, but lib/$l.cmd is missing"; done ;;
  sys) for f in $(field files README.md); do [ -f "$f" ] || fail "files lists $f, but it is missing"; done ;;
esac

# --- 2. banix root ---
curl -fsSL --retry 5 --retry-all-errors --retry-delay 3 -o "$WORK/batget.bat" "https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin/releases/download/$BANIX_TAG/batget.bat"
export BANIX_ROOT; BANIX_ROOT=$(win "$ROOT")
if [ -n "$USED" ]; then run "$(win "$WORK/batget.bat") -y -L en install $USED" || fail "batget could not install $USED"; fi
case "$KIND" in
  cli|system) mkdir -p "$ROOT/.babin/$ID"; cp bin/*.cmd "$ROOT/.babin/$ID/"
    for f in $(field src README.md); do cp "src/$f" "$ROOT/.babin/$ID/"; done ;;
  lib) mkdir -p "$ROOT/.balib/$ID"; cp lib/*.cmd "$ROOT/.balib/$ID/" ;;
esac

# --- 3. build and run ---
HELP=--help; [ "$SHIM" = no ] && HELP=/?
if [ "$KIND" = cli ] || [ "$KIND" = system ]; then
  if [ "$ID" = bac ]; then BAC=$ROOT/.babin/bac/bac.cmd
  else BAC=$WORK/bac.bat; curl -fsSL --retry 5 --retry-all-errors --retry-delay 3 -o "$BAC" "https://github.com/$OWNER/bac-cli-in-batchfile-for-pm_batget/releases/download/$BAC_TAG/bac.bat"; fi
  for src in "$ROOT/.babin/$ID"/*.cmd; do
    n=$(basename "$src" .cmd)
    run "$(win "$src") $HELP" > "$WORK/$n.modular.txt" 2>&1 || { cat "$WORK/$n.modular.txt"; fail "$n $HELP fails"; }
    echo "build $n"
    run "$(win "$BAC") -o $(win "$OUT/$n.bat") $(win "$src")" || fail "bac could not build $n"
    if grep -q 'call "%~dp0\.\.\\\.\.\\\.balib\\' "$OUT/$n.bat"; then fail "$n.bat still calls a library file"; fi
    run "$(win "$OUT/$n.bat") $HELP" > "$WORK/$n.single.txt" 2>&1 || { cat "$WORK/$n.single.txt"; fail "the built $n.bat $HELP fails"; }
    cmp -s "$WORK/$n.modular.txt" "$WORK/$n.single.txt" || { diff "$WORK/$n.modular.txt" "$WORK/$n.single.txt" || true; fail "$n.bat prints other help than $n.cmd"; }
  done
fi
if [ "$KIND" = system ]; then
  for b in $BINS; do cmp -s "$b.bat" "$OUT/$b.bat" || fail "$b.bat in the repository is not the build of bin/$b.cmd; rebuild it with bac"; done
fi

# tests: test/<name>.cmd prints lines that must equal test/<name>.out.
# They get ROOT (the banix root), LIB (its .balib) and BIN (where the commands are), and run once
# with the modular commands and once with the built ones.
export ROOT LIB BIN
ROOT=$(win "$ROOT"); LIB=$ROOT\\.balib
MODES=modular; { [ "$KIND" = cli ] || [ "$KIND" = system ]; } && MODES="modular built"
for t in $(git ls-files 'test/*.cmd'); do
  name=$(basename "$t" .cmd)
  [ -f "test/$name.out" ] || continue
  for mode in $MODES; do
    if [ "$mode" = modular ]; then BIN=$ROOT\\.babin\\$ID; else BIN=$(win "$OUT"); fi
    run "cd /d $(win "$PKG/test") && call .\\$name.cmd" > "$WORK/test.$name.$mode.txt" 2>&1 || true
    if diff <(tr -d '\r' < "test/$name.out") <(tr -d '\r' < "$WORK/test.$name.$mode.txt"); then echo "test $name ($mode): ok"
    else fail "test $name ($mode) printed other lines than test/$name.out"; fi
  done
done

# SHA256SUMS: every installable file, then every built file
git ls-files | grep -E '^(bin/[^/]+\.cmd|src/[^/]+|lib/[^/]+\.cmd|[a-z0-9-]+/[^/]+\.ps1|[a-z0-9-]+\.bat)$' | while read -r f; do sha256sum "$f"; done | sed 's/ \*/  /' > "$OUT/SHA256SUMS"
( cd "$OUT" && for b in *.bat; do [ -f "$b" ] && [ ! -f "$PKG/$b" ] && sha256sum "$b" | sed 's/ \*/  /'; done ) >> "$OUT/SHA256SUMS" 2>/dev/null || true
cat "$OUT/SHA256SUMS"

# --- 4. release ---
[ "${GITHUB_ACTIONS:-}" = true ] || { echo "not on GitHub Actions: no release"; exit 0; }
[ "$GITHUB_EVENT_NAME" = push ] || [ "$GITHUB_EVENT_NAME" = workflow_dispatch ] || { echo "$GITHUB_EVENT_NAME: no release"; exit 0; }
[ "$GITHUB_REF" = refs/heads/main ] || { echo "$GITHUB_REF: no release"; exit 0; }
TAG=v$VERSION
if gh release view "$TAG" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then echo "$TAG is released already"; exit 0; fi
if [ "$KIND" = cli ]; then NOTES="Install with \`batget install $ID\`. Every command is also attached as one .bat file that runs without banix around it. SHA256SUMS covers every installable and every attached file."
elif [ "$KIND" = system ]; then NOTES="Download batget.bat into an empty folder and run \`batget install banix\`; then \`batget search\`, \`batget show <id>\`, \`batget install <id>\`."
else NOTES="Install with \`batget install $ID\`. SHA256SUMS covers every installable file."; fi
gh release create "$TAG" --repo "$GITHUB_REPOSITORY" --target "$GITHUB_SHA" --title "$TAG" --notes "$NOTES" "$OUT"/* || fail "release $TAG failed"
echo "released $TAG"

if [ -n "${INDEX_TOKEN:-}" ]; then
  GH_TOKEN=$INDEX_TOKEN gh api "repos/$OWNER/$INDEX/dispatches" -f event_type=package-released \
    -F "client_payload[id]=$ID" -F "client_payload[version]=$VERSION" && echo "asked $INDEX to rebuild its catalog"
else
  echo "no INDEX_TOKEN: the catalog follows on its hourly run"
fi
