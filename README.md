# GitHub 即时案例交付 · 动手实践

这是分享《用 GitHub 网页交付即时案例》的配套实操仓库原型。
里面就是 PPT 演示用的两个核心文件：`index.html`（案例页）和 `.github/workflows/deploy.yml`（部署工作流）。

## 现场演示动线（约 1 分钟，照着走即可）

演示目标：让观众亲眼看到「改动 → 推送 → 固定链接实时更新」，而不是看静态截图。

| 步骤 | 动作 | 观众会看到 | 话术要点 |
| --- | --- | --- | --- |
| 1 | 打开 https://bingyuan-test.github.io/case-demo/ | 页面顶部**自证条**：`构建 #8 · commit d13e02e · 部署时间` | "这行不是浏览器生成的，是 Actions 部署时写进去的——证明这个页面是哪次提交、什么时候上线的" |
| 2 | 点页面上的「点我验证交付」按钮 | 提示文字出现 | "这是活的页面，截图做不到" |
| 3 | 终端跑 `./demo-live.sh "现场演示 <当前时间>"`（Windows 用 `demo-live.bat "..."`） | 一条命令完成改文案 → commit → push | "我只改了一行字，推送触发自动部署" |
| 4 | 等约 40 秒，刷新同一个链接 | 虚线框文案变成你刚输入的话；自证条构建号 +1、commit 换了 | "URL 没变，内容变了——这就是即时交付" |
| 5 | 切到仓库 Actions 页 | 最新一条绿勾，约 20-40 秒 | "绿勾就是上线成功，红叉点进去看日志" |

**自证条为什么可信**：`deploy.yml` 里的 `Inject build info` 步骤在部署时用
`GITHUB_RUN_NUMBER` / `GITHUB_SHA` / `date -u` 把占位符替换成真实值，
服务端注入、观众本地无法伪造。每次 push 都会变。

**演示前检查**：① 页面能打开（HTTP 200）；② `gh auth status` 已登录；
③ 本地仓库 `git status` 干净。若现场网络不佳，第 3 步可改为在网页直接编辑 `index.html` 后 Commit。

## 环境前提

- 已安装 Git（本机 `git version 2.55.0` ✓）
- 一个 GitHub 账号
- 已安装并登录 GitHub CLI：`gh auth status`（本机已登录 `Bingyuan-test`；若换机器需 `gh auth login`）

## 三步走：从本地到固定链接

### 1. 建公开仓库并克隆到本地

```bash
# 方式 A：GitHub CLI（推荐）
gh repo create case-demo --public --clone
cd case-demo

# 方式 B：先在本目录 git init，再在网页建空仓库后关联
git init
git remote add origin https://github.com/<你的用户名>/case-demo.git
```

> 免费版 Pages 只支持公开仓库；私有仓库需要 Pro。

### 2. 本地起服务预览（别推半成品）

```bash
python -m http.server 8000
# 浏览器打开 http://localhost:8000 看一遍
```

把本仓库的 `index.html` 和 `.github/workflows/deploy.yml` 复制进去。

### 3. 提交并推送 → 自动上线

```bash
git add .
git commit -m "feat: 初始化可交付案例页与部署工作流"
git branch -M main
git push -u origin main
```

推完后到仓库 **Settings → Pages → Source** 选 **GitHub Actions**（只需做一次），
然后打开 **Actions** 页签看绿勾。约 1 分钟后拿到固定链接：

- 项目站：`https://<用户名>.github.io/case-demo/`
- （若仓库名恰为 `<用户名>.github.io` 则是用户站，全站只有一个）

## 验证「交付」而非「截图」

1. 修改 `index.html` 里的任意文案（例如按钮文字）
2. `git add . && git commit -m "fix: 更新演示文案" && git push`
3. 等 Actions 绿勾，**刷新同一个链接** —— 内容变了，URL 没变

这就是 PPT 里反复强调的：固定链接 + 自动过程 + 可回溯内容。

## 常见坑（对应 PPT 踩坑页）

| 现象 | 原因 | 修法 |
| --- | --- | --- |
| CSS/JS 全 404 | 项目站链接带 `/repo/` 前缀，资源按根目录引 | Vite 设 `base: '/repo/'` |
| 内页刷新 404 | SPA 没有服务端 rewrite | 复制 `index.html` 为 `404.html` |
| API Key 泄露 | 前端字符串人人可读 | 密钥放后端代理 |
| 私有仓库打不开 | 免费版要求公开仓库 | 用公开仓库或升级 Pro |

## 首次部署会遇到三个"隐藏关卡"（本次实战踩过并已解决）

1. **Pages 站点未创建**：第一次跑 workflow 在 `Configure Pages` 报 `Get Pages site failed ... Not Found`。
   解决：`configure-pages@v5` 加 `with: enablement: true`；若 token 权限不足（报 `Resource not accessible by integration`），
   用有 `repo` scope 的账号 token 调一次 API 建站点：
   `gh api -X POST repos/<用户>/<仓库>/pages -f build_type=workflow`
   站点只需建一次，之后 workflow 就能正常发布。
2. **Windows 推送报 `CRYPT_E_REVOCATION_OFFLINE`**：git 的 schannel 吊销服务器连不上。
   解决：`git config --global http.schannelCheckRevoke false`（TLS 仍加密）。
3. **推送弹登录框失败 / `could not read Username`**：让 gh 接管 git 凭证助手即可：
   `gh auth setup-git`。

## 已验证的线上结果

- 仓库：https://github.com/Bingyuan-test/case-demo
- 固定链接：**https://bingyuan-test.github.io/case-demo/**（HTTP 200，HTTPS 强制开启）
- 部署：Deploy Pages 工作流 `completed / success`，约 20-40 秒
- **自证条**：已验证注入生效——线上显示 `构建 #8 · commit d13e02e · 2026-12-20 04:17:37 UTC`，无残留占位符
- **live 闭环**：已实跑 `demo-live.sh` 验证——改文案 → push → 约 40 秒后线上文案真的变了、构建号 +1、commit 更新；随后已还原默认文案并再次部署成功

## 工作流版本说明

`deploy.yml` 中的 Action 版本经 2026-12 GitHub 官方文档核实：

`checkout@v6` → `configure-pages@v5` → **Inject build info（sed 注入自证信息）** → `upload-pages-artifact@v4` → `deploy-pages@v4`

其中 `configure-pages@v5` 已加 `enablement: true`，用于首次自动建站点；
`Inject build info` 在上传前把 `__BUILD_INFO__` / `__RUN_NUM__` 占位符替换为真实构建号、commit 短码和 UTC 时间。
