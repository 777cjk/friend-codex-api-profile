# 发给 AI 的入口

仓库地址：<https://github.com/777cjk/friend-codex-api-profile>

AI 可以先执行：

```bash
git clone https://github.com/777cjk/friend-codex-api-profile.git
cd friend-codex-api-profile
```

请把整个 `friend-codex-api-profile` 目录交给 AI，并让它先读取 `PROMPT.md`。

如果 AI 运行在 Linux 云端，请同时让它读取 `CLOUD_EXECUTION.md`。它可以检查仓库并生成 Windows 命令，但不能把文件写入朋友的 Windows 电脑。

可以直接发送这句话：

```text
请执行这个目录里的 PROMPT.md。你是执行代理，请在我的 Windows 电脑上完成 FriendCodex 隔离配置，并按提示词做无密钥检查。不要只解释步骤，不要改动我原来的 Codex 配置，不要索取或回显 API key。完成后报告实际写入路径和未验收项。
```

朋友使用 Windows 时，AI 应优先执行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Bootstrap-FriendCodex.ps1
```

如果朋友的 Windows 还没有 Git、Node.js 或 Codex CLI，Bootstrap 会尝试使用 `winget` 安装它们。

如果电脑还没有 Git，可以直接在 Windows PowerShell 执行这个无 Git 入口：

```powershell
$p = Join-Path $env:TEMP 'Bootstrap-FriendCodex.ps1'
Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/777cjk/friend-codex-api-profile/main/windows/Bootstrap-FriendCodex.ps1' -OutFile $p
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p
```

如果 AI 自己运行在 Linux 云端，它只能报告 `ENVIRONMENT_BLOCKED`，无法替朋友操作 Windows 本机。此时必须让朋友在 Windows PowerShell 执行这些命令，或者把 AI 运行环境连接到朋友的 Windows 电脑。

这个仓库的结构是：

- `PROMPT.md` 是 AI 的执行指令
- `bin/install.sh` 是安装器
- `bin/friend-codex` 是普通档和加速档启动器
- `windows/` 是朋友 Windows 电脑使用的安装器、启动器和 DPAPI 令牌脚本
- `profiles/` 是 Codex 配置模板

当前配置对应的加速逻辑来自两项设置：

- `features.fast_mode = true` 让 Codex 保留加速入口
- `service_tier = "priority"` 让加速配置请求优先档位

如果朋友打开的是已经运行的官方 Codex/ChatGPT 窗口，新窗口会继续沿用原来的 provider，可能消耗账号额度。必须完全退出桌面进程，再通过 `windows\friend-codex.ps1 fast app` 启动 FriendCodex。启动后先运行 `windows\Test-FriendCodexRoute.ps1` 验收 API 路由。

账号登录和 API 额度的关系见 [`ROUTING.md`](ROUTING.md)。
