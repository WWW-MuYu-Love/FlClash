#!/bin/bash
# Apply this fork's patches to the concord submodule, once.
#
#   tool/apply_concord_patches.sh [common|ios]
#
# common (the default) is every platform's patch; ios adds the iOS-only
# loopback reflect. A patch already in the tree is skipped, so CI and a
# local build can both run this without applying anything twice. A patch
# that neither applies nor reverse-applies stops the build instead of
# silently shipping a core without it.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
platform="${1:-common}"

case "$platform" in
  common) patches=(concord-usage-rule-hits.patch) ;;
  ios) patches=(concord-ios-loopback.patch concord-usage-rule-hits.patch) ;;
  *)
    echo "usage: $0 [common|ios]" >&2
    exit 2
    ;;
esac

if [ ! -e "$root/concord/.git" ]; then
  echo "concord submodule is not checked out; run: git submodule update --init --recursive" >&2
  exit 1
fi

for name in "${patches[@]}"; do
  patch="$root/patches/$name"
  if git -C "$root/concord" apply --reverse --check "$patch" 2>/dev/null; then
    echo "concord patch already applied: $name"
  elif git -C "$root/concord" apply --check "$patch" 2>/dev/null; then
    git -C "$root/concord" apply "$patch"
    echo "concord patch applied: $name"
  else
    echo "concord patch does not apply cleanly: $name" >&2
    echo "the submodule is part-patched or has moved; resolve it in concord/ first" >&2
    exit 1
  fi
done
