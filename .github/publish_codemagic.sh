#!/bin/bash
# Codemagic 构建完成后自动发版到 GitHub：
# 把 FlClash-unsigned.ipa 传到 WWW-MuYu-Love/FlClash 的 release
#（正式版 tag = v<version>-ios，如 v0.9.3-ios；不存在则新建并设
# 为 Latest，已存在则只换 IPA 附件，幂等，可重复跑）。
# release-preview 分支的构建发到预览版 release（tag =
# v<version>-ios.preview，prerelease，不设为 Latest），不碰正式版。
# 预览 tag 用点不用横杠：`namesReleaseFiles` 只认
# `X.Y.Z(-[0-9A-Za-z.]+)?`，`ios-preview` 带横杠会被更新检查过滤掉。
# 需要环境变量 GH_TOKEN：GitHub Actions 里是自带的
# github.token（workflow 给 contents: write），Codemagic 里是
# 配的加密变量（细粒度 PAT，只有本仓库 Contents 写权限）。
# 未设置时跳过并以成功退出，不让发版配置缺失拖垮构建产物本身。
# 关键 API 调用失败一律报错退出，末尾回读正文与附件自检；查询/
# 新建 release 与改正文都打印 HTTP 状态码，失败时把 GitHub 的
# 错误正文一并打进日志（照搬 LiveContainer 发布脚本 2026-11-07
# 的硬化教训：令牌错配或 401/404 不可再悄悄报成功）。
set -o pipefail
# 故意不开 set -u（LiveContainer 构建 #5/#6/#8/#9 四次死在
# 「unbound variable」，runner 上原因始终未能实证；关键变量
# 在展开处加 ${VAR:-} 兜底）。

if [ -z "$GH_TOKEN" ]; then  echo "GH_TOKEN 未设置，跳过自动发版（IPA 仍在构建 artifacts 里）"
  exit 0
fi

export REPO="WWW-MuYu-Love/FlClash"
API="https://api.github.com/repos/$REPO"
UPLOADS="https://uploads.github.com/repos/$REPO"
AUTH=(-H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")

# 变量先全部给默认值再逐个赋值；提交号优先用 CI 自带的
# （Codemagic 的 CM_COMMIT / Actions 的 GITHUB_SHA），git 只作兜底。
SHA=""
MSG="（无提交信息）"
VER=""
BUILD_LINK="https://codemagic.io"
SHA=${CM_COMMIT:-${GITHUB_SHA:-$(git rev-parse HEAD 2>/dev/null || true)}}
GIT_MSG=$(git log -1 --pretty=%s 2>/dev/null || true)
if [ -n "$GIT_MSG" ]; then MSG="$GIT_MSG"; fi
FULL_VER=$(grep -m1 '^version:' pubspec.yaml 2>/dev/null | sed 's/^version: *//' || true)
VER=${FULL_VER%%+*}
if [ -z "$VER" ]; then VER="0.9.3"; FULL_VER="$VER"; fi
TAG="v${VER}-ios"
# Preview builds (release-preview branch) go to a separate preview
# release so test builds never touch the official one.
RELEASE_LABEL="正式版"
IS_PREVIEW=false
# 分支名：Codemagic 的 CM_BRANCH / Actions 的 GITHUB_REF_NAME。
BRANCH="${CM_BRANCH:-${GITHUB_REF_NAME:-}}"
# Actions 标签触发时 GITHUB_REF_NAME 是构建标签，按标签前缀还原分支。
case "$BRANCH" in
  ios-release-build-*) BRANCH=main ;;
  ios-preview-build-*) BRANCH=release-preview ;;
esac
if [ "$BRANCH" = "release-preview" ]; then
  TAG="v${VER}-ios.preview"
  RELEASE_LABEL="预览版"
  IS_PREVIEW=true
fi
if [ -n "${CM_BUILD_URL:-}" ]; then
  BUILD_LINK="$CM_BUILD_URL"
elif [ -n "${GITHUB_RUN_ID:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
  BUILD_LINK="https://github.com/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
fi
export SHA MSG VER FULL_VER TAG BUILD_LINK RELEASE_LABEL IS_PREVIEW
echo "发版：版本 $VER（$RELEASE_LABEL，tag $TAG）提交 ${SHA:0:7}（${MSG:-（无提交信息）}）"

release_id() {
  local out code
  out=$(curl -s -w $'\n%{http_code}' "${AUTH[@]}" "$API/releases/tags/$1")
  code=$(printf '%s' "$out" | tail -n 1)
  echo "查询 release（tag=$1，$REPO）→ HTTP $code" >&2
  printf '%s' "$out" | sed '$d' | python3 -c "import json,sys
try:
    print(json.load(sys.stdin).get('id',''))
except Exception:
    print('')"
}

delete_asset_if_exists() {
  local rid="$1" name="$2" aid
  aid=$(curl -s "${AUTH[@]}" "$API/releases/$rid/assets" | ASSET_NAME="$name" python3 -c "import json,os,sys
name = os.environ['ASSET_NAME']
try:
    for a in json.load(sys.stdin):
        if a.get('name') == name:
            print(a['id']); break
except Exception:
    pass")
  if [ -n "$aid" ]; then
    echo "删除旧附件 $name（asset $aid）"
    if ! curl -sf -X DELETE "${AUTH[@]}" "$API/releases/assets/$aid" >/dev/null; then
      echo "错误：删除旧附件 $name 失败（$REPO），终止发版" >&2
      exit 1
    fi
  fi
}

upload_asset() {
  local rid="$1" file="$2" name
  name=$(basename "$file")
  echo "上传 $name → release $rid"
  if ! curl -sf -X POST "${AUTH[@]}" -H "Content-Type: application/octet-stream" \
    --data-binary @"$file" "$UPLOADS/releases/$rid/assets?name=$name" >/dev/null; then
    echo "错误：上传 $name 到 release $rid 失败（$REPO），终止发版" >&2
    exit 1
  fi
}

replace_assets() {
  local rid="$1"; shift
  local f
  for f in "$@"; do
    delete_asset_if_exists "$rid" "$(basename "$f")"
    upload_asset "$rid" "$f"
  done
}

# ---- 发版 release（正式版 tag = v<version>-ios，预览版 tag = v<version>-ios-preview）
REL=$(release_id "$TAG")
if [ -z "$REL" ]; then
  echo "创建$RELEASE_LABEL release $TAG"
  CREATE_JSON=$(python3 -c "import json,os
sha = os.environ['SHA']
is_preview = os.environ.get('IS_PREVIEW', 'false') == 'true'
print(json.dumps({'tag_name': os.environ['TAG'], 'name': os.environ['TAG'],
  'body': f'**Commit:** [{sha}](https://github.com/{os.environ[\"REPO\"]}/commit/{sha})\\n**Build:** {os.environ[\"BUILD_LINK\"]}\\n\\n由 CI 自动构建发布。',
  'draft': False, 'prerelease': is_preview, 'make_latest': 'false' if is_preview else 'true'}))")
  CREATE_OUT=$(curl -s -w $'\n%{http_code}' -X POST "${AUTH[@]}" "$API/releases" -d "$CREATE_JSON")
  CREATE_CODE=$(printf '%s' "$CREATE_OUT" | tail -n 1)
  echo "新建$RELEASE_LABEL release $TAG → HTTP $CREATE_CODE" >&2
  if [[ "$CREATE_CODE" != 2* ]]; then
    echo "新建$RELEASE_LABEL release 未成功，GitHub 返回：$(printf '%s' "$CREATE_OUT" | sed '$d')" >&2
  fi
  REL=$(printf '%s' "$CREATE_OUT" | sed '$d' | python3 -c "import json,sys
try:
    print(json.load(sys.stdin).get('id',''))
except Exception:
    print('')")
fi
if [ -z "$REL" ]; then
  echo "错误：无法定位或新建$RELEASE_LABEL release $TAG（$REPO），终止发版" >&2
  exit 1
fi
# 更新内容：上次已发布版本 commit 到本次提交之间的标题，去掉
# bump/merge，输出中文条目（后续提交标题约定用中文，见
# .agents/rules.md；已有英文标题靠下面映射表+词组替换兜底）。
# 范围不能只看构建 tag：失败构建的 tag 会把整批截断漏掉。
# App 更新弹窗解析标记段内的 "- " 条目，标记外正文保持原样。
PREV_BODY=$(curl -s "${AUTH[@]}" "$API/releases/$REL" | python3 -c "import json,sys
try:
    print(json.load(sys.stdin).get('body') or '')
except Exception:
    print('')")
export PREV_BODY
PREV_SHA=$(printf '%s' "$PREV_BODY" | sed -n -E 's/.*\*\*Commit:\*\* \[([0-9a-f]{40})\].*/\1/p' | head -n 1)
NOTES=""
BASE_DESC=""
if [ -n "$PREV_SHA" ] && [ "$PREV_SHA" != "$SHA" ] && git merge-base --is-ancestor "$PREV_SHA" HEAD 2>/dev/null; then
  RANGE="$PREV_SHA..HEAD"; BASE_DESC="上次发布 ${PREV_SHA:0:7}"
elif [ "$PREV_SHA" = "$SHA" ]; then
  # 同一提交重发：保留旧正文里的更新内容，不重新算范围。
  NOTES=$(printf '%s' "$PREV_BODY" | sed -n '/flclash:changelog:begin/,/flclash:changelog:end/p' | grep '^- ' || true)
  BASE_DESC="同提交重发，沿用旧条目"
else
  PREV_TAG=""
  for t in $(git tag --merged HEAD --list 'ios-preview-build-*' --sort=-creatordate 2>/dev/null); do
    if [ "$(git rev-list -n 1 "$t" 2>/dev/null)" != "$SHA" ]; then PREV_TAG="$t"; break; fi
  done
  if [ -n "$PREV_TAG" ]; then RANGE="$PREV_TAG..HEAD"; BASE_DESC="$PREV_TAG"; else RANGE="-20 HEAD"; BASE_DESC="最近20条"; fi
fi
if [ -z "$NOTES" ]; then
  NOTES=$(git log $RANGE --reverse --no-merges --pretty=%s 2>/dev/null | python3 -c "
import re, sys
exact = {
 'add MuYu GitHub entry and contributor to about page': '关于页加 GitHub 入口和贡献者',
 'external tunnel stop wins over on-demand': '外部开关关隧道不再被按需运行拉起',
 'only-proxy switch also filters usage statistics': '仅统计代理流量开关对统计页生效',
 'default env watermark custom color to pink': '环境水印自定义颜色默认粉色',
 'light and dark theme-color app icons with appearance follow': '图标分浅色白底/深色黑底两套，自动深浅跟随',
 'prettier update prompt with folded release notes': '更新弹窗文案美化，带更新内容折叠展开',
 'optional native Liquid Glass style in theme settings': '主题液态玻璃加 iOS 原生样式选项',
 'formal-style left half on usage card, keep week bars': '仪表盘流量卡左半换正式版样式',
 'split usage page into overview and trend cards': '流量统计拆成概括卡和趋势卡',
 'formal rule-hit cards and traffic rankings on usage page': '统计页加规则命中卡片和流量排行',
 'app attribution on jailbreak/TrollStore, usage clear/refresh actions': '越狱/巨魔显示真实 App 归属，统计页加删除/刷新',
 'declare libproc for iOS in concord patch, harden external stop': '修复应用归属编译问题，外部开关再补两个洞',
 'formal card colors and formal status card style by default': '卡片换正式版颜色，状态卡默认正式版风格',
}
phrases = [
 ('usage page', '流量统计页'), ('usage card', '流量卡'), ('status card', '状态卡'),
 ('app icons', 'App 图标'), ('app icon', 'App 图标'), ('about page', '关于页'),
 ('theme settings', '主题设置'), ('update prompt', '更新弹窗'),
 ('release notes', '更新内容'), ('traffic rankings', '流量排行'),
 ('rule-hit', '规则命中'), ('on-demand', '按需运行'),
 ('external tunnel stop', '外部关隧道'), ('env watermark', '环境水印'),
 ('Liquid Glass', '液态玻璃'), ('formal-style', '正式版样式'),
 ('formal', '正式版'), ('by default', '设为默认'), ('default', '默认'),
 ('optional', '可选'), ('native', '原生'), ('style', '风格'),
 ('colors', '颜色'), ('color', '颜色'), ('cards', '卡片'), ('card', '卡片'),
 ('add ', '新增'), ('fix ', '修复'), ('keep ', '保留'), ('split ', '拆分'),
]
seen, out = set(), []
for line in sys.stdin:
    s = line.strip()
    if not s or re.match(r'(?i)chore.*bump|merge', s):
        continue
    s = re.sub(r'^(feat|fix|perf|refactor|docs|style|test|build|ci|chore)(\([^)]*\))?!?: ', '', s)
    if s in exact:
        s = exact[s]
    elif not re.search(r'[\u4e00-\u9fff]', s):
        for en, zh in phrases:
            s = s.replace(en, zh)
    if s and s not in seen:
        seen.add(s); out.append('- ' + s)
print('\n'.join(out))
" || true)
fi
export NOTES
echo "更新内容（$BASE_DESC）："
echo "${NOTES:-（无）}"
BODY_JSON=$(python3 -c "import json,os
sha = os.environ['SHA']; msg = os.environ['MSG']
notes = os.environ.get('NOTES', '').strip()
body = f\"**Commit:** [{sha}](https://github.com/{os.environ['REPO']}/commit/{sha})\\n**Version:** {os.environ['FULL_VER']}\\n**Message:** {msg}\\n**Build:** {os.environ['BUILD_LINK']}\\n\"
if notes:
    body += f\"\\n<!-- flclash:changelog:begin -->\\n## 更新内容\\n{notes}\\n<!-- flclash:changelog:end -->\\n\"
body += \"\\n由 CI 自动构建发布。\"
print(json.dumps({'body': body}))")
PATCH_OUT=$(curl -s -w $'\n%{http_code}' -X PATCH "${AUTH[@]}" "$API/releases/$REL" -d "$BODY_JSON")
PATCH_CODE=$(printf '%s' "$PATCH_OUT" | tail -n 1)
echo "更新$RELEASE_LABEL release 正文 → HTTP $PATCH_CODE" >&2
if [[ "$PATCH_CODE" != 2* ]]; then
  echo "错误：更新$RELEASE_LABEL release 正文失败（$REPO，HTTP $PATCH_CODE）：$(printf '%s' "$PATCH_OUT" | sed '$d')" >&2
  exit 1
fi
# 只发 iOS 包，不带校验文件；顺带清掉各 release 旧的校验附件，
# 发布页最终只剩 IPA。
replace_assets "$REL" "FlClash-unsigned.ipa"
if ! curl -s "${AUTH[@]}" "$API/releases?per_page=100" | python3 -c "
import json, sys
for rel in json.load(sys.stdin):
    for asset in rel.get('assets', []):
        if 'SHA256SUMS' in asset.get('name', ''):
            print(asset['id'], asset['name'])
" | while read -r aid aname; do
  echo "删除校验附件 $aname（asset $aid）"
  if ! curl -sf -X DELETE "${AUTH[@]}" "$API/releases/assets/$aid" >/dev/null; then
    echo "错误：删除校验附件 $aname 失败（$REPO），终止发版" >&2
    exit 1
  fi
done; then
  echo "错误：清理校验附件失败（$REPO），终止发版" >&2
  exit 1
fi

# ---- 发后自检：回读核对，缺一即报错退出
CHECK=$(curl -s "${AUTH[@]}" "$API/releases/$REL")
echo "$CHECK" | python3 -c "import json,sys
rel = json.load(sys.stdin)
names = [a.get('name') for a in rel.get('assets', [])]
if names != ['FlClash-unsigned.ipa']:
    print('自检失败：release 附件不是只有 IPA：' + ','.join(names), file=sys.stderr)
    sys.exit(1)
print('自检通过：release ' + rel.get('tag_name', '') + ' 附件：' + ','.join(names))"
echo "$RELEASE_LABEL $TAG 已发布：https://github.com/$REPO/releases/tag/$TAG"
