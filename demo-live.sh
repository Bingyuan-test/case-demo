#!/usr/bin/env bash
# 现场演示一键脚本：改页面上的「现场改动」文案 → commit → push → 约 40 秒后上线
# 用法： ./demo-live.sh "现场演示 12:30"
# 参数不传则自动填当前时间

set -e
cd "$(dirname "$0")"

NOTE="${1:-现场演示 $(date '+%H:%M:%S')}"

# 用 python 改 index.html 中 live-note 的文字（保留前面的 tag 标签），跨平台且避免 sed 中文转义问题
python3 - "$NOTE" <<'PY'
import sys, re, io
note = sys.argv[1]
p = "index.html"
s = io.open(p, encoding="utf-8").read()
new = '<div class="live-note" id="live-note"><span class="tag">现场改动</span>%s</div>' % note
s2, n = re.subn(r'<div class="live-note" id="live-note">.*?</div>', new, s, count=1, flags=re.S)
if n != 1:
    raise SystemExit("未找到 live-note 节点，请检查 index.html")
io.open(p, "w", encoding="utf-8").write(s2)
print("已改文案:", note)
PY

git add index.html
git commit -m "demo: 现场改动 - ${NOTE}"
git push
echo ""
echo "✓ 已推送。约 40 秒后刷新 https://bingyuan-test.github.io/case-demo/ 查看变化"
echo "  自证条会显示新的构建号 / commit / 部署时间，证明这次是真的重新上线了"
