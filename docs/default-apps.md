# macOS 默认应用绑定

扩展负责右键菜单，**不改变双击文件的默认应用**。默认应用由 Launch Services 决定，Xcode 或应用更新后可能被抢走。`duti` 直接写 Launch Services 映射，优先级高于应用自己的 UTI 声明。

## 安装 duti

```bash
brew install duti
```

## 查看当前绑定

```bash
scripts/default-apps.sh check
```

等价于：

```bash
duti -x md
duti -x svg
duti -x pdf
```

## 绑定到 Edge

```bash
scripts/default-apps.sh apply --bundle com.microsoft.edgemac
```

脚本会执行：

```bash
duti -s com.microsoft.edgemac net.daringfireball.markdown all
duti -s com.microsoft.edgemac public.svg-image all
duti -s com.microsoft.edgemac com.adobe.pdf all
```

## 先确认 UTI

不同 macOS 版本对 `.md` / `.svg` 的 UTI 可能不同：

```bash
mdls -name kMDItemContentTypeTree -raw /path/to/file.md
mdls -name kMDItemContentTypeTree -raw /path/to/file.svg
```

如果输出不是脚本里的 UTI，按实际值改 `scripts/default-apps.sh` 的 `TYPES`。

## 常用 bundle id

| 应用 | Bundle ID |
|---|---|
| Microsoft Edge | `com.microsoft.edgemac` |
| Safari | `com.apple.Safari` |
| VS Code | `com.microsoft.VSCode` |
| Trae CN | `com.trae.cn`（以实际安装为准） |
| Typora | `abnerworks.Typora` |
| TextEdit | `com.apple.TextEdit` |

## 恢复

把 `--bundle` 换成原来的 app bundle id 再执行一次。必要时重建 Launch Services：

```bash
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
  -kill -r -domain local -domain system -domain user
killall Finder
```
