# 与 AutoStart、CLI-WeChat-Bridge 的关系

三个项目各管一段，不互相覆盖：

```text
访达 / Trae folderOpen
        │
        ▼
claude-code-autostart      启动 Claude Code
        │                  （访达六菜单、原生/微信桥接、Trae 侧边栏）
        ▼
Claude Code / CLI-WeChat-Bridge

Trae / VS Code 资源管理器
        │
        ▼
trae-open-with             打开文件（浏览器 / WPS）
                           macOS 默认应用绑定
```

| 项目 | 触发位置 | 负责 | 是否依赖微信 |
|---|---|---|---|
| `claude-code-autostart` | 访达右键、Trae folderOpen | 启动 Claude Code；访达六菜单；Trae 侧边栏自动关闭 | `wechat` 模式依赖 |
| `trae-open-with` | Trae/VS Code 资源管理器/编辑器右键 | 用浏览器/WPS 打开文件；默认应用绑定 | 否 |
| `CLI-WeChat-Bridge` | 由 auto-start 的 `wechat` 模式调用 | 微信登录、会话镜像、审批/提问、结果推送 | 本体 |

## 为什么不把文件菜单放进 auto-start

- auto-start 的六个访达菜单是“**从访达启动 Claude Code**”；`trae-open-with` 是“**在编辑器里打开文件**”，触发位置和用途都不同。
- 两者都涉及“右键菜单”，但一个是 macOS Finder Services，一个是 VS Code/Trae 扩展菜单，安装方式和生命周期不同。
- 拆开后，不用装微信桥接的人也能只用文件打开菜单，不用装扩展的人也能只用自动启动。

## 为什么侧边栏在 auto-start

在 Trae 里，自动启动 Claude Code 和自动关侧边栏是同一个“终端优先”场景的配套动作；侧边栏 hook 依赖 Claude Code `SessionStart`，和启动器在同一个项目里更自然。`trae-open-with` 不处理侧边栏。
