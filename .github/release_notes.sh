#!/bin/bash
# 生成 Release 更新说明，版式照 0.9.7：
#   **Commit:** / **Version:** / **Message:** / **Build:**
#   <!-- flclash:changelog:begin --> ## 更新内容 - 条目 <!-- end -->
# App 更新弹窗解析标记段内的 "- " 条目。
#
# 用法: release_notes.sh <tag> <version> [base] [commit]
#   base   上次发布提交，缺省从现有 Release 正文的 Commit 行推；
#          推不出就取最近 20 条。
#   commit 本次发布提交，缺省 HEAD。
# 环境: BUILD_URL 构建链接；GH_TOKEN 有则读现有 Release 正文定范围。
set -o pipefail

TAG="${1:?tag}"
VER="${2:?version}"
BASE="${3:-}"
COMMIT="${4:-HEAD}"
REPO="${GITHUB_REPOSITORY:-WWW-MuYu-Love/FlClash}"
BUILD_URL="${BUILD_URL:-https://github.com/$REPO/actions}"
SHA=$(git rev-parse "$COMMIT")
MSG=$(git log -1 --pretty=%s "$SHA")

PREV_BODY=""
if [ -n "${GH_TOKEN:-}" ] && command -v gh >/dev/null 2>&1; then
  PREV_BODY=$(gh release view "$TAG" --repo "$REPO" --json body -q .body 2>/dev/null || true)
fi
PREV_SHA=$(printf '%s' "$PREV_BODY" |
  sed -n -E 's/.*\*\*Commit:\*\* \[([0-9a-f]{40})\].*/\1/p' | head -n 1)

NOTES=""
if [ -z "$BASE" ] && [ -n "$PREV_SHA" ]; then
  if [ "$PREV_SHA" = "$SHA" ]; then
    # 同一提交重发：保留旧正文里的更新内容，不重新算范围。
    NOTES=$(printf '%s' "$PREV_BODY" |
      sed -n '/flclash:changelog:begin/,/flclash:changelog:end/p' |
      grep '^- ' || true)
  elif git merge-base --is-ancestor "$PREV_SHA" "$SHA" 2>/dev/null; then
    BASE="$PREV_SHA"
  fi
fi

if [ -z "$NOTES" ]; then
  if [ -n "$BASE" ]; then
    RANGE="$BASE..$SHA"
  else
    RANGE="-20 $SHA"
  fi
  # 只收 feat/fix/perf，去掉前缀；有中文条目时只留中文（作者版
  # 英文提交不进说明），一条中文都没有才全留。去重，最多 50 条。
  NOTES=$(git log $RANGE --reverse --no-merges --pretty=%s | python3 -c "
import re, sys
rows = []
for line in sys.stdin:
    s = line.strip()
    m = re.match(r'^(feat|fix|perf)(\([^)]*\))?!?: (.+)$', s)
    if not m:
        continue
    s = m.group(3).strip()
    if s and s not in rows:
        rows.append(s)
zh = [s for s in rows if re.search(r'[\u4e00-\u9fff]', s)]
for s in (zh or rows)[:50]:
    print('- ' + s)
")
fi

cat <<EOF
**Commit:** [$SHA](https://github.com/$REPO/commit/$SHA)
**Version:** $VER
**Message:** $MSG
**Build:** $BUILD_URL
EOF
if [ -n "$NOTES" ]; then
  cat <<EOF

<!-- flclash:changelog:begin -->
## 更新内容
$NOTES
<!-- flclash:changelog:end -->
EOF
fi
cat <<EOF

由 CI 自动构建发布。
EOF
