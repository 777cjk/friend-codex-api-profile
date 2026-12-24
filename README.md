# 朋友版 Codex API 配置包

这是一个可交给配置 AI 执行的仓库。Windows 是当前朋友设备的目标系统。发送给 AI 时，优先把本仓库和 `PROMPT.md` 一起提供。`PROMPT.md` 是唯一执行入口，其他文件是它要落地的配置和脚本。

这套配置复用现有 Codex 路线的结构。

- 朋友继续用自己的 ChatGPT/Codex 账号登录。
- Codex 请求通过 `model_providers.friend_api` 发送到 API 端点。
- API 令牌只从朋友电脑的环境变量或本机加密存储读取，不写入仓库。
- `fast_mode = true` 保留 Codex 界面的加速入口。
- `friend-api-fast` 配置把 `service_tier` 设为 `priority`。它可能消耗更高额度，默认配置保持普通档。

## 这套交付物是什么

- **仓库** 负责保存配置模板、令牌读取脚本和安装器。
- **提示词** 负责告诉 AI 如何在朋友的 Windows 电脑上执行安装、保留登录态和做无密钥检查。
- **不是**把 API key 写进去的压缩包。真实令牌仍由你单独提供给朋友，或者由朋友在自己的钥匙串中录入。

## 先说清楚的边界

官方 ChatGPT 网页和官方 ChatGPT 桌面应用不能仅靠提示词把账号订阅额度替换成另一把 API 密钥。这个包适用于支持自定义 Codex provider 的 Codex CLI/桌面运行方式。账号登录和 API 计费身份仍然分开。

云端 AI 的执行边界见 [`CLOUD_EXECUTION.md`](CLOUD_EXECUTION.md)。仓库可以被云端 AI 拉取和检查，但 Windows 安装必须在朋友 Windows 本机执行，或者给 AI 接入 Windows 远程终端。

真正的 API 密钥不要提交到 Git、不要写进 TOML，也不要粘贴到聊天记录。给朋友使用时建议为他创建单独、可撤销、有限额的 API 令牌。

## Windows 安装

在 PowerShell 中执行：

```powershell
git clone https://github.com/777cjk/friend-codex-api-profile.git
cd friend-codex-api-profile
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Bootstrap-FriendCodex.ps1
```

`Bootstrap-FriendCodex.ps1` 会先确认当前确实是 Windows 本机，再尝试用 `winget` 安装 Git、Node.js LTS 和官方 `@openai/codex` CLI，最后运行 FriendCodex 隔离配置。Windows 自带 PowerShell 是唯一预期已有的执行入口。

默认使用当前 API provider 的 `https://yf.xqdgsy.com/v1` 和 `gpt-5.6-sol`。需要换成自己的 API 入口或模型时，在 Bootstrap 中显式传入：

```powershell
.\windows\Bootstrap-FriendCodex.ps1 -ApiBaseUrl 'https://your-api.example/v1' -Model 'your-model-id'
```

如果提示 `BOOTSTRAP_BLOCKED_WINGET`，先从 Microsoft App Installer 安装 `winget`，重新打开 PowerShell 后再运行 Bootstrap。安装软件可能弹出 UAC 或安装协议确认，需要朋友本人完成。

如果电脑还没有 Git，可以直接在 Windows PowerShell 下载 Bootstrap。这个入口只依赖 Windows 自带 PowerShell 和网络：

```powershell
$p = Join-Path $env:TEMP 'Bootstrap-FriendCodex.ps1'
Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/777cjk/friend-codex-api-profile/main/windows/Bootstrap-FriendCodex.ps1' -OutFile $p
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p
```

安装令牌。脚本会使用 Windows 当前用户的 DPAPI 加密保存，不把明文写入配置文件：

```powershell
& "$env:APPDATA\FriendCodex\home\bin\Set-FriendCodexToken.ps1"
```

普通档：

```powershell
.\windows\friend-codex.ps1 stable
```

桌面端加速档：

```powershell
.\windows\friend-codex.ps1 fast app
```

桌面端必须在启动前完全退出已有 ChatGPT/Codex 窗口。正在运行的桌面进程会继续使用它启动时的 provider，打开新窗口不会自动切换到 FriendCodex 配置。启动器遇到已有进程会返回 `DESKTOP_APP_ALREADY_RUNNING` 并停止。

安装和录入 token 后，先做 API 路由验收：

```powershell
.\windows\Test-FriendCodexRoute.ps1
```

预期输出是 `route=api ... provider=friend_api`。这个检查只调用 `/models`，不会创建模型任务。

账号登录和 API 额度是两个独立路由。`requires_openai_auth = true` 只保留账号登录要求，真正决定模型请求和额度归属的是 `model_provider = "friend_api"`。完整说明见 [`ROUTING.md`](ROUTING.md)。

也可以直接在终端运行 `windows\friend-codex.cmd`。首次启动时，Codex 仍会要求朋友登录自己的账号。登录态保存在 `%APPDATA%\FriendCodex\home`。

## macOS 安装

把整个目录交给朋友后，在 macOS 终端执行：

```bash
cd friend-codex-api-profile
./bin/install.sh
```

安装器会创建隔离目录：

```text
~/Library/Application Support/FriendCodex/home
```

它不会覆盖朋友原来的 `~/.codex`。

安装 API 令牌，二选一：

```bash
export FRIEND_CODEX_API_TOKEN='由你单独发送的令牌'
```

或写入朋友自己的钥匙串：

```bash
security add-generic-password \\
  -a "$USER" \\
  -s friend-codex-api-token \\
  -w '由你单独发送的令牌' \\
  -U
```

建议使用钥匙串方式。令牌来源脚本是 `bin/friend-codex-token`，Codex 只会通过这个脚本读取。

## 启动

普通 API 档：

```bash
./bin/friend-codex stable
```

加速 API 档：

```bash
./bin/friend-codex fast
```

启动桌面端时，把 `app` 放在档位后面：

```bash
./bin/friend-codex fast app
```

首次启动时，Codex 仍会要求朋友登录自己的账号。登录态保存在隔离的 FriendCodex home 中，API 令牌保存在钥匙串中。

## 关于“加速”按钮

`profiles/friend-api-base.config.toml` 打开了 Codex 的 `fast_mode` 功能，因此客户端具备加速入口。`friend-api-fast.config.toml` 同时把 API 请求的 `service_tier` 设为 `priority`。

Codex 不提供一个通用配置项，让第三方 API 档位在每个官方桌面按钮点击时动态改变。要切换 API 档位，先退出 Codex，再使用上面的 `stable` 或 `fast` 启动命令。不要在 Codex 正在运行时直接覆盖配置文件。

## 回滚

Windows 删除隔离目录即可回滚，不会删除朋友原来的 Codex 配置：

```powershell
Remove-Item -Recurse -Force "$env:APPDATA\FriendCodex"
```

删除隔离目录即可回滚这套配置，朋友原来的 Codex home 不受影响：

```bash
rm -rf "$HOME/Library/Application Support/FriendCodex"
```
