#!/bin/bash
# ============================================================
# get-change.sh - write a 'changes' file into every revision folder of a system
#
#   ./scripts/get-change.sh systems/<name> <language> [first] [last]
#
# For revision folders that are already there (systems/<name>/r1, r2, r3, ...) and have
# no change set yet - snapshots copied by hand, or taken from somewhere else.
# scripts/git_downloader writes commits.xml, so this is not needed after a download.
#
# Each 'changes' file lists the files that differ from the previous revision, one per
# line, paths relative to the revision folder with forward slashes:
#
#   D "src/Support/Gone.php"      deleted  (was in r<N-1>, gone in r<N>)
#   A "src/Support/New.php"       added
#   M "src/Support/Str.php"       modified (content differs from r<N-1>)
#
# scripts/nicadpp reads them as its change set (CHANGES=auto, the default) instead of
# hashing both snapshots itself at every revision. The results are the same either way.
#
# The revisions must be consecutive: r<N>'s 'changes' is against r<N-1>. The first
# revision of the range lists every file as added, which is harmless - nicadpp runs the
# first revision as a baseline anyway.
#
# The Windows version of this script is get-change.ps1 (run through get-change.bat).
# ============================================================
set -u

usage() {
    echo "Usage: ./scripts/get-change.sh systems/<name> <language> [first] [last]"
    echo "  e.g. ./scripts/get-change.sh systems/somerepo java"
    echo "       ./scripts/get-change.sh systems/somerepo php 1 200"
    echo "  language: java, c, cs, py, php, rb, rs, swift, go, js, ts, kt, scala, ... or an extension"
    exit 99
}
[ $# -lt 2 ] && usage
repo=$1
lang=$2
first=${3:-0}
last=${4:-999999999}
[ -d "$repo" ] || { echo "*** Error: '$repo' does not exist"; exit 1; }

case "$(printf '%s' "$lang" | tr 'A-Z' 'a-z')" in
    java)             exts="java" ;;
    c)                exts="c h" ;;
    cpp|c++|cxx)      exts="cpp cc cxx hpp hh hxx" ;;
    cs|c#|csharp)     exts="cs" ;;
    py|python)        exts="py" ;;
    js|javascript)    exts="js" ;;
    ts|typescript)    exts="ts tsx" ;;
    php)              exts="php" ;;
    go)               exts="go" ;;
    rs|rust)          exts="rs" ;;
    kt|kotlin)        exts="kt kts" ;;
    swift)            exts="swift" ;;
    rb|ruby)          exts="rb" ;;
    scala)            exts="scala sc" ;;
    objc|objective-c) exts="m mm" ;;
    dart)             exts="dart" ;;
    pl|perl)          exts="pl pm" ;;
    lua)              exts="lua" ;;
    *)                exts="${lang#.}" ;;
esac

find_args=()
for e in $exts; do
    [ ${#find_args[@]} -gt 0 ] && find_args+=(-o)
    find_args+=(-iname "*.$e")
done

command -v md5sum > /dev/null 2>&1 || { echo "*** Error: md5sum not found"; exit 1; }

# ---- revision folders: <prefix><number>, in the range, numerically sorted -------------
revs=()
for d in "$repo"/*/; do
    [ -d "$d" ] || continue
    b=${d%/}; b=${b##*/}
    n=$(printf '%s' "$b" | sed -n 's/^[A-Za-z_.-]*\([0-9][0-9]*\)$/\1/p')
    [ -n "$n" ] || continue
    n=$((10#$n))
    [ "$n" -ge "$first" ] && [ "$n" -le "$last" ] || continue
    revs+=("$n	$b")
done
[ ${#revs[@]} -gt 0 ] || { echo "*** Error: no revision folders of $repo in the range $first..$last"; exit 1; }

sorted=()
while IFS= read -r line; do sorted+=("${line#*	}"); done < <(printf '%s\n' "${revs[@]}" | LC_ALL=C sort -n -k1,1)

echo "System   : $repo"
echo "Language : $lang ($(printf '%s' "$exts" | tr ' ' ','))"
echo "Revisions: ${#sorted[@]}  (range $first..$last)"
echo

t=$(mktemp -d) || exit 1
trap 'rm -rf "$t"' EXIT INT TERM

# path<TAB>md5 of every source file of a revision, sorted by path
hash_rev() {
    ( cd "$1" && find . -type f \( "${find_args[@]}" \) -print0 2> /dev/null \
      | xargs -0 -r md5sum 2> /dev/null ) \
    | awk '{ h = substr($0, 1, 32); p = substr($0, 35); sub(/^\.\//, "", p); print p "\t" h }' \
    | LC_ALL=C sort -t'	' -k1,1
}

: > "$t/prev"
i=0
for b in "${sorted[@]}"; do
    i=$((i + 1))
    hash_rev "$repo/$b" > "$t/cur"
    : > "$t/A"; : > "$t/M"; : > "$t/D"
    # FILENAME, not NR == FNR: the first revision of the range has an empty "prev"
    awk -F'\t' -v P="$t/prev" -v A="$t/A" -v M="$t/M" -v D="$t/D" '
        FILENAME == P { h[$1] = $2; next }
                      { cur[$1] = 1
                        if ($1 in h) { if (h[$1] != $2) print $1 > M }
                        else                            print $1 > A }
        END           { for (f in h) if (!(f in cur))   print f > D }
    ' "$t/prev" "$t/cur"
    {
        LC_ALL=C sort "$t/D" | sed 's/^/D "/; s/$/"/'
        LC_ALL=C sort "$t/A" | sed 's/^/A "/; s/$/"/'
        LC_ALL=C sort "$t/M" | sed 's/^/M "/; s/$/"/'
    } > "$repo/$b/changes"
    printf '[%d/%d] %-14s A:%-7s M:%-7s D:%s\n' \
        "$i" "${#sorted[@]}" "$b" "$(wc -l < "$t/A")" "$(wc -l < "$t/M")" "$(wc -l < "$t/D")"
    mv "$t/cur" "$t/prev"
done

echo
echo "Done. 'changes' written into ${#sorted[@]} revision folders."
