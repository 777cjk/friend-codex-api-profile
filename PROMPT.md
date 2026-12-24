# 交给 AI 执行的唯一提示词

你现在是执行代理。请直接读取本目录的 `README.md`、`bin/` 和 `profiles/`，在目标 Mac 上完成配置。不要只给教程，不要重新设计一套方案。

请在 macOS 上配置一套隔离的 FriendCodex 环境，目标如下：

1. 保持我自己的 ChatGPT/Codex 账号登录。首次启动时允许官方登录流程出现，登录态保存到 `~/Library/Application Support/FriendCodex/home`。
2. 模型请求走 OpenAI Responses 兼容 API，provider 名称为 `friend_api`，地址使用我提供的 API base URL。
3. API 令牌只通过 `friend-codex-token` 命令从环境变量 `FRIEND_CODEX_API_TOKEN` 或 macOS 钥匙串 `friend-codex-api-token` 读取。不要把令牌写进 TOML、脚本、日志、Git 或聊天记录。
4. 在 provider 中保留 `requires_openai_auth = true`，让账号登录和 API 调用同时存在。
5. 普通档使用 `service_tier = "default"`。加速档使用 `service_tier = "priority"`，并保留 `features.fast_mode = true`。
6. 为普通档和加速档各生成一个配置文件，并提供 `friend-codex stable` 与 `friend-codex fast` 两个启动入口。
7. 不修改我原来的 `~/.codex`，不复制其他账号的 auth.json，不读取或回显已有密钥。
8. 启动前只做配置完整性检查。不要真实调用模型、不要自动登录、不要发送消息、不要付款。

执行顺序：

1. 检查目标机器是否为 macOS、Codex CLI 是否存在、目标目录是否可写。
2. 运行 `./bin/install.sh`，把配置安装到 `~/Library/Application Support/FriendCodex/home`。
3. 不触碰 `~/.codex`、生产配置、其他账号的 `auth.json` 或已有密钥。
4. 如果 API token 尚未配置，只提示用户在自己的钥匙串中执行安装命令。不要索取、回显或写入聊天记录。
5. 先用 `./bin/friend-codex stable --help` 做无网络启动检查。若用户明确要求桌面端，再提示退出已有 Codex 后执行 `./bin/friend-codex fast app`。
6. 最后报告实际写入的路径、已配置的 provider、普通档和加速档的差异，以及尚未做的真实登录和 API 调用验收。

交付时请明确说明：账号登录态与 API 计费身份是分开的，`priority` 可能消耗更多额度，官方桌面按钮是否能动态切换第三方 API 档位取决于客户端能力。
