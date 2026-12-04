#!/usr/bin/env bash
# Builds README.md and README_RU.md of the index from the package records.
# Packages: repositories <id>-<kind>-in-<language>-for-pm_batget of the owner, plus every override
# <id>/README.md here (its repo field wins). A record is read at the latest release, or at the
# default branch while there is none. A record that does not parse keeps its previous catalog row.
set -euo pipefail

OWNER=slnknrr-dev
SUFFIX=-for-pm_batget
WORK=$(mktemp -d)

table() { tr -d '\r' < "$1" | awk '/^\| field \| value \|/ { t = 1 } t && /^\|/ { print; next } t { exit }'; }
field() {
  table "$2" | awk -F'|' -v k="$1" '{ gsub(/^ +| +$/, "", $2); if ($2 == k) { v = $3; gsub(/^ +| +$/, "", v); gsub(/`|\[\]|\[|\]/, "", v); print v; exit } }'
}
summary() { tr -d '\r' < "$1" | awk 'NR > 1 && NF { print; exit }'; }
oldrow() { [ -f "$1" ] && grep -F "| [$2][] |" "$1" | head -1 | sed 's/^| \[[^]]*\]\[\] | //; s/ |$//' || true; }

declare -A REPO
for name in $(gh api --paginate "users/$OWNER/repos?per_page=100" --jq ".[] | select(.name | endswith(\"$SUFFIX\")) | .name"); do
  id=${name%$SUFFIX}
  case $id in *-in-*) id=${id%-in-*} ;; esac
  for k in cli lib sys meta; do id=${id%-$k}; done
  REPO[$id]=$OWNER/$name
done
for f in */README.md; do
  [ -f "$f" ] || continue
  id=${f%/README.md}
  r=$(field repo "$f")
  if [ -n "$r" ]; then REPO[$id]=$r
  elif [ "$(field kind "$f")" = meta ]; then REPO[$id]=-   # a meta package lives in the index only
  fi
done

declare -A CAT EN RU
for id in $(printf '%s\n' "${!REPO[@]}" | sort); do
  repo=${REPO[$id]}
  tag=""
  d=$WORK/$id; mkdir -p "$d"
  if [ "$repo" = - ]; then
    cp "$id/README.md" "$d/README.md"; [ -f "$id/README_RU.md" ] && cp "$id/README_RU.md" "$d/README_RU.md"
  else
  tag=$(gh release view --repo "$repo" --json tagName --jq .tagName 2>/dev/null || true)
  ref=${tag:+?ref=$tag}
  gh api -H 'Accept: application/vnd.github.raw' "repos/$repo/contents/README.md$ref" > "$d/README.md" 2>/dev/null || rm -f "$d/README.md"
  gh api -H 'Accept: application/vnd.github.raw' "repos/$repo/contents/README_RU.md$ref" > "$d/README_RU.md" 2>/dev/null || rm -f "$d/README_RU.md"
  fi
  if [ ! -s "$d/README.md" ] || [ -z "$(field kind "$d/README.md")" ] || [ -z "$(field version "$d/README.md")" ]; then
    echo "::warning::$id ($repo${tag:+ @ $tag}): no record in README.md; the catalog keeps its previous row"
    en=$(oldrow README.md "$id"); ru=$(oldrow README_RU.md "$id")
    [ -n "$en" ] || continue
    CAT[$id]=other; EN[$id]=$en; RU[$id]=${ru:-$en}
    continue
  fi
  CAT[$id]=$(field category "$d/README.md"); CAT[$id]=${CAT[$id]:-other}
  EN[$id]=$(summary "$d/README.md")
  RU[$id]=$( [ -s "$d/README_RU.md" ] && summary "$d/README_RU.md" || true ); RU[$id]=${RU[$id]:-${EN[$id]}}
  echo "$id: ${CAT[$id]} ${tag:-default branch}"
done

ORDER="system users net vendor compat dev lib"
for c in $(printf '%s\n' "${CAT[@]}" | sort -u); do [[ " $ORDER " == *" $c "* ]] || ORDER="$ORDER $c"; done

write() {
  local lang=$1 out=$2
  {
    if [ "$lang" = ru ]; then
      echo "# batget-batchfile-repos"
      echo
      echo "Индекс пакетов [batget](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin), менеджера пакетов banix. batget находит репозитории \`*$SUFFIX\` сам; этот индекс перечисляет пакеты и переопределяет их записи: \`<id>/README.md\` может задать другой репозиторий, id, лицензию или любое другое поле. Формат описан в [BATGET_RND.md](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md)."
      echo
      echo "Каталог ниже собирается сам: после каждого релиза пакета, раз в час и при изменении переопределения. Сборку и релизы пакетов делает общая workflow [package.yml](.github/workflows/package.yml)."
      echo
      echo "English: [README.md](README.md)."
    else
      echo "# batget-batchfile-repos"
      echo
      echo "Package index of [batget](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin), the package manager of banix. batget finds \`*$SUFFIX\` repositories by itself; this index lists the packages and overrides their records: \`<id>/README.md\` can set another repository, id, license or any other field. The format is described in [BATGET_RND.md](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md)."
      echo
      echo "The catalog below builds itself: after every package release, every hour, and when an override changes. Packages are checked, built and released by the shared workflow [package.yml](.github/workflows/package.yml)."
      echo
      echo "По-русски: [README_RU.md](README_RU.md)."
    fi
    for c in $ORDER; do
      ids=$(for id in "${!CAT[@]}"; do if [ "${CAT[$id]}" = "$c" ]; then echo "$id"; fi; done | sort)
      [ -n "$ids" ] || continue
      echo; echo "## $c"; echo; echo "| id | summary |"; echo "|---|---|"
      for id in $ids; do
        if [ "$lang" = ru ]; then echo "| [$id][] | ${RU[$id]} |"; else echo "| [$id][] | ${EN[$id]} |"; fi
      done
    done
    echo
    if [ "$lang" = ru ]; then echo "## Лицензия"; echo; echo "MIT, см. [LICENSE.md](LICENSE.md)."
    else echo "## License"; echo; echo "MIT, see [LICENSE.md](LICENSE.md)."; fi
    echo
    for id in $(printf '%s\n' "${!CAT[@]}" | sort); do
      if [ -f "$id/README.md" ]; then
        if [ "$lang" = ru ] && [ -f "$id/README_RU.md" ]; then echo "[$id]: $id/README_RU.md"; else echo "[$id]: $id/README.md"; fi
      else
        echo "[$id]: https://github.com/${REPO[$id]}"
      fi
    done
  } > "$out.new"
  mv "$out.new" "$out"
}
write en README.md
write ru README_RU.md
echo "catalog: ${#CAT[@]} packages"
