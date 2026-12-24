# 云端 AI 的执行边界

这个仓库的安装目标是朋友的 Windows 电脑，不是运行 AI 的云端 Linux 容器。

云端 AI 可以完成这些动作：

- 拉取并阅读这个 GitHub 仓库
- 检查脚本和配置模板
- 生成给 Windows 本机执行的命令
- 解释 `ENVIRONMENT_BLOCKED`、`BOOTSTRAP_BLOCKED_WINGET` 等状态

云端 AI 无法通过拉取仓库获得这些能力：

- 访问朋友 Windows 的 `%APPDATA%`
- 操作朋友 Windows 的 Codex 登录窗口
- 把文件写入朋友的本机
- 读取朋友 Windows 的 API token
- 代替朋友完成 Windows UAC、浏览器登录或隐藏输入

因此，AI 如果运行在 Linux 云端，正确结果是报告 `ENVIRONMENT_BLOCKED`，然后把 Windows PowerShell 命令交给朋友。把 Codex 安装到云端只会改变云端临时环境，不能完成朋友 Windows 的登录和本机配置。

要让 AI 直接执行安装，必须满足其中一个条件：

1. 在朋友 Windows 上运行具备终端权限的本地 AI 客户端。
2. 给当前 AI 会话接入可控的 Windows 远程桌面或远程终端。
3. 朋友本人在 Windows PowerShell 执行 `windows/Bootstrap-FriendCodex.ps1`，再把输出回传给云端 AI。

API token 仍应在朋友 Windows 本机通过 `Set-FriendCodexToken.ps1` 的隐藏输入录入，不发送给云端聊天。
