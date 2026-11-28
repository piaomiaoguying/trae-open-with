# Trae Open With

在 Trae CN / VS Code 的资源管理器右键菜单里增加两个入口：

- **用浏览器打开**：Markdown、SVG、图片、PDF、HTML
- **用WPS打开**：Word、Excel、PPT、WPS、OpenDocument 等文档

一个零依赖的本地扩展，不修改第三方扩展；另外附带 macOS 默认应用绑定脚本。

## 亮点

- **一个扩展，两个菜单**：不依赖 `techer.open-in-browser`，也不复制第三方代码。
- **菜单位置置顶**：统一使用 `group: "navigation"`，右键文件时直接出现在顶部。
- **按扩展名精确匹配**：SVG 不会被当成所有 `.xml`，Office 文件也不会和浏览器文件混在一起。
- **app 可配置**：浏览器默认 `Microsoft Edge`，WPS 默认 `wpsoffice`，都可以在设置里改。
- **安装器安全注册**：Trae CN / VS Code 的 `extensions.json` 覆盖前备份，失败回滚；不碰其他扩展。
- **默认应用独立**：`scripts/default-apps.sh` 用 `duti` 绑定 `.md` / `.svg` / `.pdf`，不依赖扩展。

## 适用场景

- 在 Trae / VS Code 里看 Markdown、SVG、图片、PDF，希望一键用浏览器打开，而不是编辑器内置预览。
- 在编辑器里管理 Office 文档，希望右键直接用 WPS 打开。
- macOS 上 Xcode 或应用更新老是把 `.md` / `.svg` 的默认应用抢走，希望固定到 Edge 等应用。

## 和另外两个项目的关系

| 项目 | 负责 |
|---|---|
| `claude-code-autostart` | 从访达/Trae 自动启动 Claude Code；访达六个菜单；Trae 侧边栏自动关闭 |
| **`trae-open-with`（本项目）** | 在 Trae/VS Code 里打开文件；macOS 默认应用绑定 |
| `CLI-WeChat-Bridge` | 微信桥接；只和 auto-start 的 `wechat` 模式有关 |

本项目**不依赖微信桥接**，也不处理 Claude Code 的启动。详细边界见 [docs/relationship.md](docs/relationship.md)。

## 支持的文件类型

| 菜单 | 文件类型 |
|---|---|
| 用浏览器打开 | `.html`、`.md`、`.svg`、`.png`、`.jpg`、`.jpeg`、`.gif`、`.webp`、`.bmp`、`.ico`、`.pdf` |
| 用WPS打开 | `.pptx`、`.ppt`、`.pptm`、`.potx`、`.potm`、`.ppsx`、`.ppsm`、`.dps`、`.dpt`、`.odp`、`.otp`、`.docx`、`.doc`、`.docm`、`.dotx`、`.dotm`、`.rtf`、`.wps`、`.wpt`、`.odt`、`.ott`、`.xlsx`、`.xls`、`.xlsm`、`.xltx`、`.xltm`、`.csv`、`.tsv`、`.et`、`.ett`、`.ods`、`.ots` |

## 环境

- macOS
- Python 3（安装器用它注册 `extensions.json`）
- Trae CN 或 VS Code
- 可选：`duti`（默认应用绑定）

## 安装

```bash
git clone https://github.com/piaomiaoguying/trae-open-with.git
cd trae-open-with
./install.sh                 # 默认装到 Trae CN
./install.sh --target vscode # 装到 VS Code
./install.sh --target both   # 两边都装
```

安装位置：

- Trae CN：`~/.trae-cn/extensions/piaomiaoguying.trae-open-with-1.0.0-universal/`
- VS Code：`~/.vscode/extensions/piaomiaoguying.trae-open-with-1.0.0-universal/`

安装器会备份旧的扩展目录和 `extensions.json`，然后注册扩展；失败会回滚。

安装后执行 `Developer: Reload Window`。如果之前改过 `techer.open-in-browser` 或旧 `open-with-wps`，请先禁用旧扩展，否则右键菜单会出现重复的“用浏览器打开/用WPS打开”。

## 配置

在 Trae CN / VS Code 设置中搜索 `trae-open-with`：

| 配置 | 默认 | 说明 |
|---|---|---|
| `trae-open-with.browserApp` | `Microsoft Edge` | “用浏览器打开”使用的 macOS app 名称。macOS 上 Edge 的名称是 `Microsoft Edge`（带空格）。 |
| `trae-open-with.wpsApp` | `wpsoffice` | “用WPS打开”使用的 app 名称。WPS 的 app 名通常是 `wpsoffice`，不是 `WPS Office`。 |

也可以直接写 `settings.json`：

```json
{
  "trae-open-with.browserApp": "Microsoft Edge",
  "trae-open-with.wpsApp": "wpsoffice"
}
```

## 默认应用绑定（可选）

扩展只负责右键菜单；文件双击时的默认应用由 macOS Launch Services 决定。`duti` 可以绕过应用更新反复抢占：

```bash
brew install duti
scripts/default-apps.sh check
scripts/default-apps.sh apply --bundle com.microsoft.edgemac
```

默认绑定 `.md`、`.svg`、`.pdf` 到 `com.microsoft.edgemac`（Edge）。可以换 bundle id，例如 Safari `com.apple.Safari`、VS Code `com.microsoft.VSCode`。详细说明和 UTI 排查见 [docs/default-apps.md](docs/default-apps.md)。

## 排查

### 右键菜单没有出现

- 执行 `Developer: Reload Window`。
- 确认扩展面板里有 **Trae Open With**。
- 确认没有同时启用旧的 `techer.open-in-browser` / `open-with-wps`，否则可能混淆。
- 只对文件生效；文件夹不会显示这两个菜单。

### 点了没反应 / 报找不到应用

- 浏览器：macOS 上 Edge 的 app 名是 `Microsoft Edge`，不是 `MicrosoftEdge`。
- WPS：app 名是 `wpsoffice`，不是 `WPS Office`。
- 可以在 Terminal 里先验证：`open -a "Microsoft Edge" /path/to/file.md`。

### 扩展更新后消失

Trae CN / VS Code 的扩展同步或升级可能重写 `extensions.json`。重新执行 `./install.sh` 即可；扩展目录本身在 `~/.trae-cn/extensions` 或 `~/.vscode/extensions`。

### 默认应用改不回来

`scripts/default-apps.sh` 只执行 `duti -s`；需要恢复时把 `--bundle` 换成原来的 app bundle id 再执行一次。必要时重建 Launch Services 缓存，见 [docs/default-apps.md](docs/default-apps.md)。

## 已知限制

- 仅支持 macOS；`open -a` 和 `duti` 都是 macOS 机制。
- 本地 unpacked 扩展，不发布到应用市场；Trae CN 的扩展同步可能重置注册。
- 浏览器/WPS 的 app 名称因安装方式而异，需要在设置里确认。
- 默认应用绑定是系统级行为，执行前请确认目标 bundle id。

## 开发与测试

```bash
bash tests/test-extension.sh   # 扩展语法、manifest、路径检查
bash tests/test-install.sh     # 临时 HOME 中安装/注册/卸载
bash tests/test-default-apps.sh # 用假 duti 验证绑定命令
```

## License

MIT。见 [LICENSE](LICENSE)。
