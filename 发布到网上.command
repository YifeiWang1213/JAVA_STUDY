#!/bin/bash
# 同步两个仓库：content/ → 私有内容仓库；其余网站代码 → 公开仓库（GitHub Pages）
cd "$(dirname "$0")"
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -x /usr/bin/git ] && git() { /usr/bin/git "$@"; }

sync_repo() {
  local name="$1"
  echo ""
  echo "== $name =="
  if git ls-remote --exit-code origin main >/dev/null 2>&1; then
    git add -A
    git commit -m "本地更新 $(date '+%Y-%m-%d %H:%M')" >/dev/null 2>&1
    git pull --rebase origin main || { echo "❌ 同步失败，请把上面的报错发给我"; exit 1; }
  fi
  git add -A
  git commit -m "本地更新 $(date '+%Y-%m-%d %H:%M')" >/dev/null 2>&1
  git push -u origin main || {
    echo "❌ 推送失败。如果提示要密码：用户名填 GitHub 用户名，密码填 GitHub Token"
    exit 1
  }
}

(cd content && sync_repo "文章内容（私有仓库）") || exit 1
node scripts/build.js
(cd content && git add -A && git commit -m "重建索引" >/dev/null 2>&1 && git push origin main)
sync_repo "网站代码（公开仓库）"

echo ""
echo "✅ 发布完成：https://yifeiwang1213.github.io/JAVA_STUDY/"
