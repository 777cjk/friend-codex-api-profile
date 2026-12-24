# 发给 AI 的入口

仓库地址：<https://github.com/777cjk/friend-codex-api-profile>

AI 可以先执行：

```bash
git clone https://github.com/777cjk/friend-codex-api-profile.git
cd friend-codex-api-profile
```

请把整个 `friend-codex-api-profile` 目录交给 AI，并让它先读取 `PROMPT.md`。

可以直接发送这句话：

```text
请执行这个目录里的 PROMPT.md。你是执行代理，请在我的 Windows 电脑上完成 FriendCodex 隔离配置，并按提示词做无密钥检查。不要只解释步骤，不要改动我原来的 Codex 配置，不要索取或回显 API key。完成后报告实际写入路径和未验收项。
```

朋友使用 Windows 时，AI 应优先执行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Install-FriendCodex.ps1
```

这个仓库的结构是：

- `PROMPT.md` 是 AI 的执行指令
- `bin/install.sh` 是安装器
- `bin/friend-codex` 是普通档和加速档启动器
- `windows/` 是朋友 Windows 电脑使用的安装器、启动器和 DPAPI 令牌脚本
- `profiles/` 是 Codex 配置模板

当前配置对应的加速逻辑来自两项设置：

- `features.fast_mode = true` 让 Codex 保留加速入口
- `service_tier = "priority"` 让加速配置请求优先档位
