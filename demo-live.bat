@echo off
chcp 65001 >nul
REM 现场演示一键脚本（Windows 版）：改页面「现场改动」文案 -> commit -> push -> 约 40 秒后上线
REM 用法： demo-live.bat "现场演示 12:30"
REM 不传参数则自动填当前时间

cd /d "%~dp0"

set "NOTE=%~1"
if "%NOTE%"=="" (
  for /f "tokens=1-3 delims=: " %%a in ("%time%") do set "NOTE=现场演示 %%a:%%b:%%c"
)

python -c "import sys,re,io; note=sys.argv[1]; p='index.html'; s=io.open(p,encoding='utf-8').read(); new='<div class=\"live-note\" id=\"live-note\"><span class=\"tag\">现场改动</span>'+note+'</div>'; s2,n=re.subn(r'<div class=\"live-note\" id=\"live-note\">.*?</div>',new,s,count=1,flags=re.S); sys.exit('未找到 live-note 节点' ) if n!=1 else io.open(p,'w',encoding='utf-8').write(s2); print('已改文案:',note)" "%NOTE%"

git add index.html
git commit -m "demo: 现场改动 - %NOTE%"
git push
echo.
echo OK 已推送。约 40 秒后刷新 https://bingyuan-test.github.io/case-demo/ 查看变化
echo 自证条会显示新的构建号 / commit / 部署时间，证明这次是真的重新上线了
