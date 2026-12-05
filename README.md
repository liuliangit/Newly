# Newly

[English](README.en.md) · 简体中文

免费开源的 macOS 访达右键新建工具，基于 [MacNewFile](https://github.com/GarfieldFluffJr/MacNewFile) 持续开发。

## 功能

- 新建 TXT、Markdown、Word（DOCX）、Excel（XLSX）、PowerPoint（PPTX）。
- 在当前目录打开终端、复制当前目录路径。
- 菜单栏切换简体中文 / English，选择会保存，访达菜单下次打开时生效。
- 统一文件类型图标；菜单栏使用单色品牌图标，应用图标使用蓝绿色原图。
- 主程序退出后，访达右键扩展继续启用；主程序不自动开机常驻。

## 安装与使用

1. 从本仓库 Releases 下载 Newly ZIP，解压后将 Newly.app 放入“应用程序”。
2. 首次打开 Newly，在“系统设置 → 通用 → 登录项与扩展”中启用 Newly 访达扩展。macOS 27 可能将其列在“文件提供程序”下。
3. 在本地文件夹或桌面空白处右键，使用“新建文件”。
4. 如需切换语言，打开 Newly，在菜单栏选择语言。随后可选择“退出”，右键功能仍可使用。

安装包为 Apple Silicon（arm64）与 Intel（x86_64）通用构建；Intel 仅完成编译检查，尚未实机验收。

目前为本地 ad-hoc 签名构建，未获 Apple 公证。若系统阻止首次打开，可在系统设置“隐私与安全性”中核对来源后允许，或按下方步骤自行构建。不要求关闭 Gatekeeper 或 SIP。

## 构建

需要 macOS、Xcode 16 或更新版本及其命令行工具。项目最低部署版本为 macOS 13；当前版本在 macOS 27.2.1 编译验证，尚未覆盖所有系统版本。

```bash
git clone https://github.com/liuliangit/Newly.git
cd Newly
./scripts/build.sh
```

应用位于 `build/Build/Products/Release/Newly.app`，ZIP 位于 `build/release/`。内部工程及 bundle ID 保留上游名称以延续安装身份，不影响显示名称 Newly。不要同时启用 MacNewFile 和 Newly 的同身份扩展。

## 挂载卷与侧边栏图标（3.2.6）

macOS 会对 Finder Sync 直接监听的卷根目录使用扩展应用图标（FB16171915）。Newly 不需要接管卷图标，因此只监听本机文件系统，不再直接注册外接盘、磁盘映像或网络挂载卷，也不再每三秒轮询挂载卷。

- 本地目录：继续使用右键“新建文件”。
- 挂载卷：不再注入右键菜单，改用 Finder 工具栏“新建文件”按钮。五种文件、复制路径及打开终端入口保留。
- 添加按钮：Finder → 显示 → 自定义工具栏，将“新建文件”拖入工具栏。该按钮不依赖目录监听范围。
- 系统“文件提供程序”列表中的开关实际对应 `com.apple.FinderSync`，不代表 Newly 是云盘驱动。

已在本机 NFS 网盘验收：扩展开启、新开窗口显示默认磁盘图标；侧边栏一次点击打开网盘；工具栏在网盘目录实际创建 TXT。USB 实机尚未测试。

## 已验证与限制

- macOS 27.2.1 上构建和签名完整性检查通过。
- 隔离测试验证中英文菜单、五种文件类型图标、含中文及特殊字符的目录创建和重名编号。
- DOCX/XLSX 的 ZIP/XML 结构检查通过；PPTX 改为完整空白模板并已在本机 WPS 实际打开验证。其他 Office 版本仍待完整兼容性验收。
- iCloud Drive 中的 FinderSync 右键菜单受系统限制，包括同步到 iCloud 的桌面或文稿。
- Finder 扩展仍是系统管理的独立进程；退出主程序并不意味着所有组件零后台进程。
- 扩展沿用上游的 AppleScript 文件创建方式和较宽文件访问权限，后续计划继续收敛。

## 卸载

先在系统设置中关闭 Newly 扩展，退出 Newly，再删除应用。可选删除 `~/Library/Application Support/Newly`，清除语言偏好。

## 贡献与许可证

欢迎提交问题和改进，参见 [CONTRIBUTING.md](CONTRIBUTING.md)。

采用 [GPL-3.0](LICENSE)，保留上游版权和历史。感谢 MacNewFile 作者 Louie Yin（GarfieldFluffJr）及贡献者。本分支维护者：liuliangit。图标资源由本分支维护者提供；仓库内新增源码和品牌图标按相同 GPL-3.0 条款提供。系统 SF Symbols 不作为独立素材分发，仅通过系统 API 使用。
