#!/usr/bin/env bash
# Linux/macOS twin of data/wowsims_update.ps1, used by data/wowsims.R off Windows (the cloud sessions in
# cloud/README.md). Same steps, same version file, same refusals:
#
#   1. git fetch origin. If origin/master moved, fast-forward master and print the commits that touch the warrior,
#      Forever item, core or proto code.
#   2. If bin/wowsimcli isn't from the checked-out commit, regenerate the protos and rebuild it, plus the book's
#      character-sheet helper (data/wowsims/statsheet) as bin/wowsimcli-statsheet.
#   3. Write bin/wowsimcli.version.json ({commit, short, date, subject, built_at}) and print it as the last line.
#
# Usage: data/wowsims_update.sh [--repo DIR] [--offline] [--force]
# The repo defaults to $WOWSIMS_REPO, then ~/wowsims-forever.
set -uo pipefail

repo="${WOWSIMS_REPO:-$HOME/wowsims-forever}"; offline=0; force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) repo="$2"; shift 2 ;;
    --offline) offline=1; shift ;;
    --force) force=1; shift ;;
    *) echo "wowsims_update: unknown argument $1" >&2; exit 2 ;;
  esac
done

fail() { echo "wowsims_update: ERROR: $*" >&2; exit 1; }
say()  { echo "wowsims_update: $*"; }
g()    { git -C "$repo" "$@"; }

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"
[ -d "$repo/.git" ] || fail "no git clone at $repo (set WOWSIMS_REPO or --repo; cloud/setup.sh makes one)"
for t in git go protoc protoc-gen-go; do command -v "$t" >/dev/null || fail "$t not found on PATH (run cloud/setup.sh)"; done

bin="$repo/bin"; exe="$bin/wowsimcli"; sheet="$bin/wowsimcli-statsheet"; ver="$bin/wowsimcli.version.json"
mkdir -p "$bin"

# --- 1. Update the clone ---------------------------------------------------------------------------------------------
[ "$(g rev-parse --abbrev-ref HEAD)" = master ] || fail "the clone is not on master"
dirty="$(g status --porcelain --untracked-files=no)"
[ -z "$dirty" ] || fail "the clone has local changes; commit or stash them first:
$dirty"
old="$(g rev-parse HEAD)"
if [ "$offline" = 0 ]; then
  g fetch --quiet origin master || fail "git fetch failed (run with --offline to use the current checkout)"
  remote="$(g rev-parse origin/master)"
  if [ "$remote" != "$old" ]; then
    ahead="$(g rev-list --count origin/master..HEAD)"
    [ "$ahead" = 0 ] || fail "master has $ahead local commit(s) not on origin/master; refusing to pull"
    g merge --ff-only --quiet origin/master || fail "fast-forward to origin/master failed"
    say "updated ${old:0:7}..${remote:0:7} ($(g rev-list --count "$old..HEAD") commits)"
    rel="$(g log --oneline --no-merges "$old..HEAD" -- sim/warrior sim/common/forever sim/core proto)"
    if [ -n "$rel" ]; then
      say "commits touching sim/warrior, sim/common/forever, sim/core or proto:"; echo "$rel" | sed 's/^/    /'
    else
      say "none of them touch sim/warrior, sim/common/forever, sim/core or proto"
    fi
  else
    say "origin/master has not moved (${old:0:7})"
  fi
fi
head="$(g rev-parse HEAD)"

# --- 2. Rebuild if the binary isn't from this commit -----------------------------------------------------------------
built=""
[ -f "$ver" ] && built="$(sed -n 's/.*"commit":"\([0-9a-f]*\)".*/\1/p' "$ver")"
if [ "$force" = 1 ] || [ ! -x "$exe" ] || [ ! -x "$sheet" ] || [ "$built" != "$head" ]; then
  say "building wowsimcli at ${head:0:7} (binary was from ${built:0:7})"
  ( cd "$repo" &&
    protoc --proto_path=./proto --go_opt=Mgoogle/protobuf/descriptor.proto=google.golang.org/protobuf/types/descriptorpb \
      --go_out=./sim/core ./proto/*.proto ) || fail "protoc failed; the old binary was NOT updated"
  ( cd "$repo" && go build --tags=with_db -o "$exe.building" ./cmd/wowsimcli ) || fail "go build failed; the old binary was NOT updated"
  mv -f "$exe.building" "$exe" || fail "could not put the new binary in place"
  # The book's character-sheet helper, built against the same checkout. Build in a copy so the tracked go.mod
  # keeps its own replace line (the Windows script writes a Windows path there).
  tmp="$(mktemp -d)"; cp -r "$here/wowsims/statsheet/." "$tmp/"
  cp "$repo/go.sum" "$tmp/go.sum"
  ( cd "$tmp" && go mod edit "-replace=github.com/wowsims/forever=$repo" && go build --tags=with_db -o "$sheet.building" . ) \
    || fail "statsheet build failed"
  rm -rf "$tmp"; mv -f "$sheet.building" "$sheet" || fail "could not put the new statsheet in place"
  printf '{"commit":"%s","short":"%s","date":"%s","subject":%s,"built_at":"%s"}' \
    "$head" "${head:0:7}" "$(g log -1 --format=%cs HEAD)" \
    "$(g log -1 --format=%s HEAD | sed 's/\\/\\\\/g; s/"/\\"/g; s/^/"/; s/$/"/')" "$(date -Iseconds)" > "$ver"
  say "built ${head:0:7} ($(g log -1 --format=%cs HEAD))"
else
  say "wowsimcli is already built from ${head:0:7}"
fi

# --- 3. Report the version -------------------------------------------------------------------------------------------
cat "$ver"; echo
