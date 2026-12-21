#!/bin/sh
set -e
cd "$(dirname "$0")"
luacheck .
ast-grep scan
find . -name '*.lua' -not -path '*/Libs/*' -not -path './build/*' -exec wc -l {} + | awk -v cap=1000 -v freeze=file-length-freeze.txt '
  BEGIN { while ((getline line < freeze) > 0) { split(line, f, " "); limit["./" f[1]] = f[2] } }
  $2 != "total" { max = ($2 in limit) ? limit[$2] : cap
    if ($1 > max) { printf "%s has %d lines; the limit is %d. Split it by responsibility.\n", $2, $1, max; bad = 1 } }
  END { exit bad }'
for key in Version Interface; do
    for value in $(sed -n "s/^## $key: *//p" ShuffleStone.toc | tr -d '\r' | tr ',' ' '); do
        pattern="(^|[^0-9.])$(printf '%s' "$value" | sed 's/\./\\./g')([^0-9]|$)"
        if grep -rnE --include='*.md' --exclude-dir=release-notes --exclude-dir=build --exclude-dir=Libs --exclude-dir=.git --exclude=CHANGELOG.md "$pattern" .; then
            echo "These docs copy the TOC's $key $value, which goes stale on the next bump. Point to ShuffleStone.toc instead."
            exit 1
        fi
    done
done
find . -name '*.md' -not -path './release-notes/*' -not -path './build/*' -not -path '*/Libs/*' -not -path './.git/*' -not -name CHANGELOG.md -exec awk '
  FNR == 1 { dir = FILENAME; sub(/[^\/]*$/, "", dir) }
  {
    rest = $0
    while (match(rest, /\[[^]]*\]\([^) ]*\)/)) {
      link = substr(rest, RSTART, RLENGTH); rest = substr(rest, RSTART + RLENGTH)
      text = link; sub(/\]\(.*/, "", text); sub(/^\[/, "", text); gsub(/`/, "", text)
      target = link; sub(/^.*\]\(/, "", target); sub(/\)$/, "", target)
      if (target ~ /^(https?:|mailto:|#)/) continue
      path = target; anchor = ""
      if (index(target, "#")) { path = substr(target, 1, index(target, "#") - 1); anchor = substr(target, index(target, "#") + 1) }
      file = dir path
      if (system("test -e \"" file "\"") != 0) { printf "%s:%d links to %s, which does not exist.\n", FILENAME, FNR, target; bad = 1; continue }
      if (anchor ~ /^L[0-9]+$/) {
        n = substr(anchor, 2) + 0; line = ""; i = 0
        while (i < n && (getline l < file) > 0) { i++; line = l }
        close(file)
        if (i < n || index(line, text) == 0) { printf "%s:%d links %s to %s, but that line does not contain it. Point the link at the line that declares it.\n", FILENAME, FNR, text, target; bad = 1 }
      }
    }
  }
  END { exit bad }' {} +
