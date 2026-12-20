#!/usr/bin/env bash
# Recover the exact HUD comparison ZIP from the owner's private R7 archive.
# No game assets are sent to GitHub.
set -euo pipefail
expected='891e74838de075432f22d0a05ad5a46ef92de29a44de59fefe0d416681414559'
target_sha='06f10028da2732d7cae5bf47a7cf3be9ffd7b71adbd4dc3f469061f89ccbad79'
dest="${SK_OUTPUT_DIR:-$HOME/Downloads/SK_T00_recovered}"
target="$dest/SK_T00_R7_HUD_private.zip"
hash_file() { sha256sum -- "$1" | cut -d ' ' -f 1; }
if [[ -f "$target" ]]; then
    if [[ "$(hash_file "$target")" == "$target_sha" ]]; then
        printf 'Already recovered and verified: %s\n' "$target"
        exit 0
    fi
    echo "A different ZIP already exists at $target. Move it elsewhere first." >&2
    exit 1
fi
archive="${1:-}"
if [[ -z "$archive" ]]; then
    search="${SK_SEARCH_DIR:-$HOME/Downloads}"
    while IFS= read -r -d '' f; do
        if [[ "$(hash_file "$f")" == "$expected" ]]; then
            archive="$f"
            break
        fi
    done < <(find "$search" -type f -iname '*.zip' -print0 2>/dev/null)
fi
if [[ ! -f "$archive" ]] || [[ "$(hash_file "$archive")" != "$expected" ]]; then
    echo 'Exact private R7-M05E ZIP not found. Run again with its path as the first argument.' >&2
    exit 2
fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
url='https://raw.githubusercontent.com/loydwilliams2015-droid/starfounding-knightwander/cba5ab145a7e35d16e8b06cfcbcdd0e4216114f2/review/sk-t00-opening/review.py'
review_sha='5e5efd91f39d4dad46e7e41fe05eb2fdf77cf3432e899882be239e1b35dc5d5b'
curl --fail --silent --show-error --location "$url" --output "$tmp/review.py"
[[ "$(hash_file "$tmp/review.py")" == "$review_sha" ]] || { echo 'Review script checksum mismatch.' >&2; exit 3; }
python3 "$tmp/review.py" "$archive" --mode pack --output "$tmp"
built="$tmp/SK_T00_R7_HUD_private.zip"
[[ "$(hash_file "$built")" == "$target_sha" ]] || { echo 'Build checksum mismatch.' >&2; exit 4; }
python3 -m zipfile -t "$built"
mkdir -p "$dest"
# Fail if another process has created the file during recovery.
( set -o noclobber; cat "$built" > "$target" )
printf 'Recovered and verified: %s\n' "$target"
