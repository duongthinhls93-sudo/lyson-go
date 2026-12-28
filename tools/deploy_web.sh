#!/bin/bash
# Đưa bản đã build (build/web) lên GitHub Pages. Chạy ở nhánh main, đã đẩy hết thay đổi.
#   tools/build_web.sh && tools/deploy_web.sh "Nội dung ghi chú"
set -euo pipefail
cd "$(dirname "$0")/.."
message=$1
site=$(mktemp -d)
trap 'git worktree remove --force "$site" 2>/dev/null || true' EXIT
git fetch -q origin main gh-pages
git worktree add -q --detach "$site" origin/gh-pages
# Thay toàn bộ để file cũ không sót lại, chỉ giữ .git, .gitignore, .nojekyll.
find "$site" -mindepth 1 -maxdepth 1 ! -name .git ! -name .gitignore ! -name .nojekyll -exec rm -rf {} +
cp -r build/web/* "$site"/
cp "$site/index.html" "$site/404.html"
# Lịch tàu mới nhất do máy cập nhật trên main.
git show origin/main:assets/data/ferries.json > "$site/assets/assets/data/ferries.json"
node tools/offline_files.js "$site"
git -C "$site" add -A
git -C "$site" commit -qm "$message"
git -C "$site" push -q origin HEAD:gh-pages
git -C "$site" log -1 --oneline
# Cùng bản đó đưa lên https://lyson-go.web.app. Chạy trong GitHub Actions, nơi có khoá Firebase.
gh api -X POST 'repos/{owner}/{repo}/actions/workflows/deploy-hosting.yml/dispatches' -f ref=main
echo "Đã gọi việc đưa lên lyson-go.web.app"
