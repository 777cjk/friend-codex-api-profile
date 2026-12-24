# 交给 AI 执行的唯一提示词

你现在是执行代理。请直接读取本目录的 `README.md`、`CLOUD_EXECUTION.md`、`windows/` 和 `profiles/`，在目标 Windows 电脑上完成配置。不要只给教程，不要重新设计一套方案。

请先判断目标系统。朋友的电脑是 Windows 时，必须使用 `windows/Bootstrap-FriendCodex.ps1`、`windows/Check-FriendCodexEnvironment.ps1`、`windows/Install-FriendCodex.ps1`、`windows/friend-codex.ps1` 和 Windows 配置模板。只有目标系统明确是 macOS 时，才使用 `bin/` 下的 shell 脚本。

在 Windows 上配置一套隔离的 FriendCodex 环境，目标如下：

1. 保持我自己的 ChatGPT/Codex 账号登录。首次启动时允许官方登录流程出现，登录态保存到 `%APPDATA%\FriendCodex\home`。
2. 模型请求走 OpenAI Responses 兼容 API，provider 名称为 `friend_api`，地址使用我提供的 API base URL。
3. Windows API 令牌只通过 `windows/friend-codex-token.ps1` 从当前用户环境变量或 DPAPI 加密文件读取。不要把令牌写进 TOML、脚本、日志、Git 或聊天记录。
4. 在 provider 中保留 `requires_openai_auth = true`，让账号登录和 API 调用同时存在。
5. 普通档使用 `service_tier = "default"`。加速档使用 `service_tier = "priority"`，并保留 `features.fast_mode = true`。
6. 为普通档和加速档各生成一个配置文件，并提供 `friend-codex stable` 与 `friend-codex fast` 两个启动入口。
7. 不修改我原来的 `~/.codex`，不复制其他账号的 auth.json，不读取或回显已有密钥。
8. 启动前只做配置完整性检查。不要真实调用模型、不要自动登录、不要发送消息、不要付款。

Windows 执行顺序：

1. 检查目标机器是否为 Windows、Codex CLI 是否存在、PowerShell 是否可用、目标目录是否可写。
2. 先运行 `windows/Check-FriendCodexEnvironment.ps1`。如果输出 `ENVIRONMENT_BLOCKED`，说明当前 AI 在 Linux、云端或其他非 Windows 环境。此时不要声称已安装，不要继续写入任何配置，只把 Windows 本机命令交给用户。
3. 如果 Git、Node.js、npm 或 Codex CLI 缺失，运行 `windows/Bootstrap-FriendCodex.ps1`。它使用 Windows 自带 PowerShell 和 `winget` 安装 Git、Node.js LTS 和官方 `@openai/codex` CLI，然后运行隔离配置安装器。
4. 如果 `winget` 缺失，报告 `BOOTSTRAP_BLOCKED_WINGET`，提示用户安装 Microsoft App Installer，不能声称已经安装完成。
5. 如果 API base URL 或模型没有额外提供，使用仓库默认值。若用户提供了自定义值，使用 `-ApiBaseUrl` 和 `-Model` 传给 Bootstrap，不要把 token 拼到 URL 或命令行。
6. 不触碰原来的 `%USERPROFILE%\.codex`、生产配置、其他账号的 `auth.json` 或已有密钥。
7. 如果 API token 尚未配置，只提示用户运行 `Set-FriendCodexToken.ps1`。不要索取、回显或写入聊天记录。
8. 先用 `windows/friend-codex.ps1 stable --help` 做无网络启动检查，再运行 `windows/Test-FriendCodexRoute.ps1`。它只请求 `/models`，不发送模型任务，不显示 token。只有路由返回成功时才报告 API provider 已连通。
9. 若用户明确要求桌面端，必须先完全退出正在运行的 ChatGPT/Codex 桌面进程，再执行 `windows/friend-codex.ps1 fast app`。如果出现 `DESKTOP_APP_ALREADY_RUNNING`，不要绕过它，也不要声称已经切换路由。
10. 若出现 `DESKTOP_APP_UNAVAILABLE`，报告桌面子命令不可用，保留 CLI 启动路径。
11. 最后报告实际写入的路径、已配置的 provider、普通档和加速档的差异，以及尚未做的真实登录、桌面新窗口和 API 模型调用验收。

交付时请明确说明：账号登录态与 API 计费身份是分开的，`priority` 可能消耗更多额度，官方桌面按钮是否能动态切换第三方 API 档位取决于客户端能力。
