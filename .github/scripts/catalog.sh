#!/usr/bin/env bash
# Builds README.md and README_RU.md of the index from the package records.
# Packages: repositories <id>-<kind>-in-<language>-for-pm_batget of the owner, plus every override
# <id>/README.md here (its repo field wins). Repositories that differ only in <language> are implementations
# of one package; each is read at its latest release, and one without a release is not listed. The row shows
# the record of the newest release, of equal versions batchfile, vbscript, jscript, powershell, as batget
# chooses. A package with no released record keeps its previous catalog row.
set -euo pipefail

OWNER=slnknrr-dev
SUFFIX=-for-pm_batget
WORK=$(mktemp -d)

table() { tr -d '\r' < "$1" | awk '/^\| field \| value \|/ { t = 1 } t && /^\|/ { print; next } t { exit }'; }
field() {
  table "$2" | awk -F'|' -v k="$1" '{ gsub(/^ +| +$/, "", $2); if ($2 == k) { v = $3; gsub(/^ +| +$/, "", v); gsub(/`|\[\]|\[|\]/, "", v); print v; exit } }'
}
summary() { tr -d '\r' < "$1" | awk 'NR > 1 && NF { print; exit }'; }
# a catalog row is | [id][] | summary | implementations |; rows of older catalogs have no implementations
oldcells() { [ -f "$1" ] && grep -F "| [$2][] |" "$1" | head -1 | sed 's/^| \[[^]]*\]\[\] | //; s/ |$//' || true; }
oldrow() { local c; c=$(oldcells "$1" "$2"); case $c in *" | "*) echo "${c% | *}" ;; *) echo "$c" ;; esac; }
oldlangs() { local c; c=$(oldcells "$1" "$2"); case $c in *" | "*) echo "${c##* | }" ;; *) echo "-" ;; esac; }

# One id, several implementations: <name>-<kind>-in-<language>. Repositories of the same name and kind are
# implementations of one package; when a name is taken by another kind already, the id keeps -<kind>.
# The same rule is in batget (bg.repo.add), so both see the same ids.
declare -A IMPLS KIND_OF
lang_of() { local n=${1%$SUFFIX} l=batchfile; case $n in *-in-*) l=${n##*-in-}; l=${l%%-*} ;; esac; echo "$l"; }
rank_of() { case $1 in batchfile) echo 4 ;; vbscript) echo 3 ;; jscript) echo 2 ;; powershell) echo 1 ;; *) echo 0 ;; esac; }
vkey() { local IFS=.-+; set -- ${1#v}; printf '%05d%05d%05d' "$((10#${1:-0}))" "$((10#${2:-0}))" "$((10#${3:-0}))"; }
for name in $(gh api --paginate "users/$OWNER/repos?per_page=100" --jq ".[] | select(.name | endswith(\"$SUFFIX\")) | .name"); do
  id=${name%$SUFFIX}
  case $id in *-in-*) id=${id%-in-*} ;; esac
  kind=-
  for k in cli lib sys meta; do [ "${id%-$k}" != "$id" ] && { kind=$k; id=${id%-$k}; break; }; done
  if [ -n "${KIND_OF[$id]:-}" ] && [ "${KIND_OF[$id]}" != "$kind" ] && [ "$kind" != - ]; then id=$id-$kind; fi
  KIND_OF[$id]=$kind
  IMPLS[$id]="${IMPLS[$id]:-} $OWNER/$name"
done
for f in */README.md; do
  [ -f "$f" ] || continue
  id=${f%/README.md}
  r=$(field repo "$f")
  if [ -n "$r" ]; then IMPLS[$id]=" $r"
  elif [ "$(field kind "$f")" = meta ]; then IMPLS[$id]=" -"   # a meta package lives in the index only
  fi
done

declare -A CAT EN RU LINK LANGS
for id in $(printf '%s\n' "${!IMPLS[@]}" | sort); do
  d=$WORK/$id; mkdir -p "$d"
  best=""; bestkey=""; langs=""
  for repo in ${IMPLS[$id]}; do
    if [ "$repo" = - ]; then
      cp "$id/README.md" "$d/README.md"; [ -f "$id/README_RU.md" ] && cp "$id/README_RU.md" "$d/README_RU.md"
      best=-; break
    fi
    tag=$(gh release view --repo "$repo" --json tagName --jq .tagName 2>/dev/null || true)
    if [ -z "$tag" ]; then echo "::warning::$id: $repo has no release yet; it is not listed"; continue; fi
    r=$d/${repo#*/}; mkdir -p "$r"
    gh api -H 'Accept: application/vnd.github.raw' "repos/$repo/contents/README.md?ref=$tag" > "$r/README.md" 2>/dev/null || rm -f "$r/README.md"
    gh api -H 'Accept: application/vnd.github.raw' "repos/$repo/contents/README_RU.md?ref=$tag" > "$r/README_RU.md" 2>/dev/null || rm -f "$r/README_RU.md"
    if [ ! -s "$r/README.md" ] || [ -z "$(field kind "$r/README.md")" ]; then echo "::warning::$id: $repo @ $tag has no record in README.md"; continue; fi
    lang=$(lang_of "${repo#*/}")
    langs="$langs, $lang ${tag#v}"
    key=$(vkey "$tag")$(rank_of "$lang")
    if [[ "$key" > "$bestkey" ]]; then bestkey=$key; best=$repo; fi
  done
  if [ "$best" != - ] && [ -n "$best" ]; then
    cp "$d/${best#*/}/README.md" "$d/README.md"; rm -f "$d/README_RU.md"
    [ -f "$d/${best#*/}/README_RU.md" ] && cp "$d/${best#*/}/README_RU.md" "$d/README_RU.md"
  fi
  if [ -z "$best" ] || [ ! -s "$d/README.md" ] || [ -z "$(field kind "$d/README.md")" ]; then
    echo "::warning::$id (${IMPLS[$id]# }): no released record; the catalog keeps its previous row"
    en=$(oldrow README.md "$id"); ru=$(oldrow README_RU.md "$id")
    [ -n "$en" ] || continue
    CAT[$id]=other; EN[$id]=$en; RU[$id]=${ru:-$en}; LANGS[$id]=$(oldlangs README.md "$id"); LINK[$id]=${IMPLS[$id]# }; LINK[$id]=${LINK[$id]%% *}
    continue
  fi
  LINK[$id]=$best
  LANGS[$id]=${langs#, }; [ "$best" = - ] && LANGS[$id]=meta
  CAT[$id]=$(field category "$d/README.md"); CAT[$id]=${CAT[$id]:-other}
  EN[$id]=$(summary "$d/README.md")
  RU[$id]=$( [ -s "$d/README_RU.md" ] && summary "$d/README_RU.md" || true ); RU[$id]=${RU[$id]:-${EN[$id]}}
  echo "$id: ${CAT[$id]} ${LANGS[$id]}"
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
      echo "Пакет может быть написан на нескольких языках: репозитории \`<id>-<kind>-in-<язык>$SUFFIX\` одного имени — его реализации. batget ставит исходники новейшего релиза; при равных версиях берёт batchfile, затем vbscript, jscript, powershell, пропуская то, что эта Windows не умеет запускать. Колонка «реализации» показывает все выпущенные."
      echo
      echo "English: [README.md](README.md)."
    else
      echo "# batget-batchfile-repos"
      echo
      echo "Package index of [batget](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin), the package manager of banix. batget finds \`*$SUFFIX\` repositories by itself; this index lists the packages and overrides their records: \`<id>/README.md\` can set another repository, id, license or any other field. The format is described in [BATGET_RND.md](https://github.com/$OWNER/banix-system-in-batchfile-for-sysadmin/blob/main/BATGET_RND.md)."
      echo
      echo "The catalog below builds itself: after every package release, every hour, and when an override changes. Packages are checked, built and released by the shared workflow [package.yml](.github/workflows/package.yml)."
      echo
      echo "A package may be written in several languages: repositories \`<id>-<kind>-in-<language>$SUFFIX\` of one name are its implementations. batget installs the sources of the newest release; of equal versions it takes batchfile, then vbscript, jscript, powershell, skipping what Windows there cannot run. The implementations column lists every released one."
      echo
      echo "По-русски: [README_RU.md](README_RU.md)."
    fi
    for c in $ORDER; do
      ids=$(for id in "${!CAT[@]}"; do if [ "${CAT[$id]}" = "$c" ]; then echo "$id"; fi; done | sort)
      [ -n "$ids" ] || continue
      echo; echo "## $c"; echo
      if [ "$lang" = ru ]; then echo "| id | описание | реализации |"; else echo "| id | summary | implementations |"; fi
      echo "|---|---|---|"
      for id in $ids; do
        if [ "$lang" = ru ]; then echo "| [$id][] | ${RU[$id]} | ${LANGS[$id]} |"; else echo "| [$id][] | ${EN[$id]} | ${LANGS[$id]} |"; fi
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
        echo "[$id]: https://github.com/${LINK[$id]}"
      fi
    done
  } > "$out.new"
  mv "$out.new" "$out"
}
write en README.md
write ru README_RU.md
echo "catalog: ${#CAT[@]} packages"
