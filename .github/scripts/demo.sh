#!/usr/bin/env bash
# Demo of one banix package, run from the root of its checkout on Windows (Git Bash).
# For every demo/<name>.txt it runs the lines in a banix root and draws what the console shows into
# demo/<name>.svg: a console window, light and dark, with the commands and their real output.
# A line that should succeed and fails, or the other way round, stops the demo: the picture is also a test.
#
# demo/<name>.txt, one line each:
#   title: <text>     the title of the window (default: the package id)
#   # <text>          a comment, shown as it is
#   @<line>           run, not shown (setup)
#   !<line>           shown and run; must exit with a code other than 0
#   <line>            shown and run; must exit with 0
#   (empty)           an empty line in the picture
# Lines are batch lines. Each runs in a .cmd file of its own, with the banix root first on PATH, in a work
# folder that holds a copy of demo/files/; files stay from line to line, variables do not.
# As in any .cmd file, a literal % is written %%; the picture shows it as typed in a console, as %.
#
# 1. a banix root: BANIX_ROOT when set, else batget installs banix and the package from their releases
# 2. run every line, take the output from the code page of the console to UTF-8
# 3. replace the work folder, the root, the computer and the user with C:\demo, C:\banix, banix and user
# 4. draw demo/<name>.svg (DEMO_OUT=<folder>: write the pictures there instead)
set -euo pipefail

PKG=$PWD
OWNER=slnknrr-dev
SYSTEM=banix-system-in-batchfile-for-sysadmin
MAXCOL=${DEMO_MAXCOL:-96}
WORK=${RUNNER_TEMP:-${TMPDIR:-/tmp}}/banix-demo
fail() { echo "::error::$*"; exit 1; }
win() { cygpath -w "$1"; }

ls demo/*.txt >/dev/null 2>&1 || fail "demo/ has no <name>.txt"
ID=$(tr -d '\r' < README.md | sed -n '1s/^# //p')
[[ "$ID" =~ ^[a-z][a-z0-9-]{0,31}$ ]] || fail "the heading of README.md is not a package id: '$ID'"
OUTDIR=${DEMO_OUT:-$PKG/demo}
mkdir -p "$OUTDIR"
rm -rf "$WORK"; mkdir -p "$WORK"

# --- 1. banix root ---
if [ -n "${BANIX_ROOT:-}" ]; then
  ROOT=$(cygpath -u "$BANIX_ROOT")
  [ -d "$ROOT/.babin" ] || fail "BANIX_ROOT has no .babin: $BANIX_ROOT"
else
  ROOT=$WORK/root; mkdir -p "$ROOT"
  curl -fsSL --retry 5 --retry-all-errors --retry-delay 3 -o "$ROOT/batget.bat" \
    "https://raw.githubusercontent.com/$OWNER/$SYSTEM/HEAD/batget.bat" || fail "could not download batget.bat"
  PKGS=banix; [ "$ID" = banix ] || PKGS="banix $ID"
  printf '@echo off\r\ncd /d "%s"\r\ncall "%s" -y install %s\r\n' "$(win "$ROOT")" "$(win "$ROOT/batget.bat")" "$PKGS" > "$WORK/install.cmd"
  cmd //d //c "$(win "$WORK/install.cmd")" </dev/null || fail "batget could not install $PKGS"
fi
echo "banix root: $(win "$ROOT")"

CP=$(cmd //d //c chcp </dev/null | tr -dc '0-9')
CHARSET=CP${CP:-437}; [ "$CP" = 65001 ] && CHARSET=UTF-8
HOST=${COMPUTERNAME:-}; WHO=${USERNAME:-}

for scen in demo/*.txt; do
  name=$(basename "$scen" .txt)
  RUN=$WORK/$name; DIR=$RUN/demo
  rm -rf "$RUN"; mkdir -p "$DIR"
  [ -d demo/files ] && cp -r demo/files/. "$DIR/"
  TR=$RUN/transcript; : > "$TR"
  TITLE=$ID

  # --- 2. run ---
  n=0
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    case "$line" in
      title:*) TITLE=$(printf '%s' "${line#title:}" | sed 's/^ *//'); continue ;;
      '#'*) printf 'C\t%s\n' "$line" >> "$TR"; continue ;;
      '') printf 'B\t\n' >> "$TR"; continue ;;
    esac
    show=1; want=0; cmdl=$line
    case "$line" in
      @*) show=0; cmdl=${line#@} ;;
      !*) want=1; cmdl=${line#!} ;;
    esac
    n=$((n + 1)); step=$RUN/step$n.cmd
    { printf '@echo off\r\n'
      printf 'set "PATH=%s;%%PATH%%"\r\n' "$(win "$ROOT/.babin")"
      printf 'cd /d "%s"\r\n' "$(win "$DIR")"
      printf '%s\r\n' "$cmdl"
      printf '@exit /b %%ERRORLEVEL%%\r\n'; } > "$step"
    rc=0; cmd //d //c "$(win "$step")" > "$RUN/out" 2>&1 </dev/null || rc=$?
    if [ "$want" = 0 ] && [ "$rc" != 0 ]; then cat "$RUN/out"; fail "$name: '$cmdl' exited with $rc"; fi
    if [ "$want" = 1 ] && [ "$rc" = 0 ]; then cat "$RUN/out"; fail "$name: '$cmdl' should fail, but exited with 0"; fi
    [ "$show" = 1 ] || continue
    printf 'P\t%s\n' "${cmdl//%%/%}" >> "$TR"
    iconv -f "$CHARSET" -t UTF-8 < "$RUN/out" | tr -d '\r' | expand -t 8 | sed 's/^/O\t/' >> "$TR"
  done < "$scen"

  # --- 3. what the picture must not show ---
  perl -CSD -i -pe '
    BEGIN { ($dir, $root, $host, $who) = splice(@ARGV, 0, 4) }
    s/\Q$dir\E/C:\\demo/gi; s/\Q$root\E/C:\\banix/gi;
    s/(?<![\w\/.-])\Q$host\E(?![\w.-])/banix/gi if length $host;
    s/(?<![\w\/.-])\Q$who\E(?![\w.-])/user/gi if length $who;
  ' "$(win "$DIR")" "$(win "$ROOT")" "$HOST" "$WHO" "$TR"
  lines=$(wc -l < "$TR")
  [ "$lines" -le 60 ] || echo "::warning::$name shows $lines lines; a picture reads best under 40"

  # --- 4. picture ---
  svg=$OUTDIR/$name.svg
  LC_ALL=C.UTF-8 awk -v title="$TITLE" -v maxcol="$MAXCOL" -v prompt='C:\\demo>' -f <(cat <<'AWK'
function esc(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); return s }
function cut(s, w) { return length(s) > w ? substr(s, 1, w - 1) "\xe2\x80\xa6" : s }
BEGIN { FS = "\t"; n = 0; cols = length(title) + 16 }
{
  k[++n] = $1; t = substr($0, 3)
  t = ($1 == "P") ? cut(t, maxcol - length(prompt) - 1) : cut(t, maxcol)
  v[n] = t
  w = length(t) + ($1 == "P" ? length(prompt) + 1 : 0)
  if (w > cols) cols = w
}
END {
  if (cols > maxcol) cols = maxcol
  fs = 13; lh = 18; cw = 7.83; pad = 16; bar = 30
  W = int(pad * 2 + cols * cw + 0.999); H = bar + pad * 2 + n * lh - 5
  printf "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%d\" height=\"%d\" viewBox=\"0 0 %d %d\" role=\"img\" aria-label=\"%s\">\n", W, H, W, H, esc(title)
  printf "<title>%s</title>\n", esc(title)
  print "<style>"
  print ".bg{fill:#f7fafa}.bar{fill:#e2eeee}.edge{fill:none;stroke:#a3c4c4}.t{fill:#1f2e2e}.p{fill:#008b8b}.c{fill:#006b6b;font-weight:600}.m{fill:#668080}.h{fill:#3a5252}"
  print "text{font-family:ui-monospace,'Cascadia Mono',Consolas,'DejaVu Sans Mono',Menlo,monospace;font-size:13px;white-space:pre}"
  print "text.h{font-family:'Segoe UI',system-ui,sans-serif;font-size:12px}"
  print "@media (prefers-color-scheme:dark){.bg{fill:#0d1818}.bar{fill:#152525}.edge{stroke:#2b4747}.t{fill:#d3e1e1}.p{fill:#30d5c8}.c{fill:#7fe8df}.m{fill:#7d9999}.h{fill:#a6bdbd}}"
  print "</style>"
  printf "<rect class=\"bg\" width=\"%d\" height=\"%d\"/>\n", W, H
  printf "<rect class=\"bar\" width=\"%d\" height=\"%d\"/>\n", W, bar
  printf "<rect class=\"p\" x=\"12\" y=\"10\" width=\"10\" height=\"10\"/>\n"
  printf "<text class=\"h\" x=\"30\" y=\"19.5\">%s</text>\n", esc(title)
  bx = W - 24
  printf "<path class=\"edge\" stroke-width=\"1.2\" d=\"M%d 15.5h10M%d 10.5h9v9h-9zM%d 10l9 9M%d 19l9 -9\"/>\n", bx - 60, bx - 30, bx, bx
  printf "<rect class=\"edge\" x=\"0.5\" y=\"0.5\" width=\"%d\" height=\"%d\"/>\n", W - 1, H - 1
  y = bar + pad + fs - 2
  for (i = 1; i <= n; i++) {
    if (k[i] == "P") printf "<text x=\"%d\" y=\"%d\" xml:space=\"preserve\"><tspan class=\"p\">%s</tspan><tspan class=\"c\"> %s</tspan></text>\n", pad, y, esc(prompt), esc(v[i])
    else if (k[i] == "C") printf "<text class=\"m\" x=\"%d\" y=\"%d\" xml:space=\"preserve\">%s</text>\n", pad, y, esc(v[i])
    else if (k[i] == "O" && v[i] != "") printf "<text class=\"t\" x=\"%d\" y=\"%d\" xml:space=\"preserve\">%s</text>\n", pad, y, esc(v[i])
    y += lh
  }
  print "</svg>"
}
AWK
) "$TR" > "$svg"
  echo "demo $name: $(win "$svg") ($lines lines)"
done
