# 账号登录和 API 额度的路由说明

这套配置有两个互相独立的身份。

- ChatGPT/Codex 账号登录态负责登录、桌面权限和账号身份。
- `model_provider = "friend_api"`、`base_url` 和 token helper 决定模型请求发往哪里，以及消耗哪一侧额度。

只要新窗口实际使用 `model_provider = "openai"` 或已经运行的官方桌面进程，模型请求就会走账号会员通道。Windows 不会自动把账号请求改成 API 请求。

## 正确启动顺序

1. 完全退出已经打开的 ChatGPT/Codex 桌面应用。
2. 录入 FriendCodex 的 API token。
3. 运行 `windows/Test-FriendCodexRoute.ps1`，确认输出 `provider=friend_api`。
4. 运行 `windows/friend-codex.ps1 fast app`。
5. 之后从这个 FriendCodex 窗口新建会话。

启动器会拒绝复用已经运行的桌面进程，因为复用会保留旧 provider。桌面启动时还会把 `model_provider="friend_api"`、模型、`service_tier` 和 `features.fast_mode=true` 作为显式覆盖传给 Codex。

## 不能混用的启动方式

从 Windows 开始菜单直接打开官方 Codex/ChatGPT，再点击“新窗口”，不属于 FriendCodex 路由。它会使用官方应用自己的配置和当前账号通道。

`Test-FriendCodexRoute.ps1` 只调用 API 的 `/models` 端点，不创建模型任务。它能验证 token 和 API 入口是否连通，不能替代一次真实任务验收。
