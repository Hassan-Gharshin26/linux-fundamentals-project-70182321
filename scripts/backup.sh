#!/usr/bin/env bash
# Archive site, verify the archive, then keep the three newest copies.
set -u
fail() {
    echo "Backup: $1" >&2
    exit 1
}
if (( $# != 0 )); then
    echo "Usage: $0" >&2
    exit 2
fi
umask 077
root="$HOME/portfolio"
out="$HOME/backups"
[[ -f "$root/site/index.html" ]] || fail 'Missing site/index.html'
mkdir -p "$out" || fail 'Cannot create backup directory'
stamp=$(date -u +%Y%m%d_%H%M%S_%N) || fail 'Clock error'
archive="$out/site_$stamp.tar.gz"
tmp=$(mktemp "$out/.building.XXXXXX") || fail 'No temporary file'
trap 'rm -f -- "$tmp"' EXIT
tar -czf "$tmp" -C "$root" site || fail 'Archive creation failed'
tar -tzf "$tmp" >/dev/null || fail 'Archive is unreadable'
mv -- "$tmp" "$archive" || fail 'Cannot save archive'
export LC_ALL=C
shopt -s nullglob
files=("$out"/site_????????_??????_?????????.tar.gz)
while (( ${#files[@]} > 3 )); do
    rm -- "${files[0]}" || fail 'Rotation failed'
    files=("${files[@]:1}")
done
echo "$(date -Is) Saved $archive"
