# MIPSLE CUPS：OpenWrt 路由器网络打印服务

[English](README_EN.md) · [最新稳定版 Release](https://github.com/ywk20190318/mipsle-cups/releases/latest) · [全部 Releases](https://github.com/ywk20190318/mipsle-cups/releases) · [打印机驱动移植教程](docs/PRINTER_PORTING.md)

本项目为指定 OpenWrt 平台提供 CUPS 打印服务、Ghostscript、HP LaserJet 1010 专用驱动和 LuCI 管理界面。

> **普通用户请优先下载完整离线安装包 \`cups-hp1010-offline.zip\`。** 不需要自行编译，也不建议从不同 Release 分别下载、混合安装 APK。下载时始终进入 GitHub 的“最新稳定版”页面，避免 README 中固定版本号过期。

## 1. 支持平台与适用范围

| 项目 | 支持目标 |
|---|---|
| 路由器 | 京东云 RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | \`ramips/mt7621\` |
| 软件包架构 | \`mipsel_24kc\` |
| ABI | MIPS little-endian / musl / soft-float |
| 包管理器 | OpenWrt 25.12 的 \`apk\` |
| 运行权限 | root |

安装前在路由器 SSH 中检查系统：

\`\`\`sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
\`\`\`

本项目 Release 只针对上表所列平台。即使其他设备也使用 MIPS CPU，只要 OpenWrt 版本、Target、架构或 ABI 不同，就不能据此认为这些 APK 可以安装。**不匹配时请停止，不要强制安装。**

## 2. 最新 Release 下载

<badge color="success">首选下载</badge>

**完整离线安装包：**

[下载 cups-hp1010-offline.zip（始终指向最新稳定版）](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-hp1010-offline.zip)

[查看最新稳定版 Release 及全部资产](https://github.com/ywk20190318/mipsle-cups/releases/latest)

最新 Release 页面提供以下独立资产（文件名及包版本以 Release 页面为准）：

| 文件 | 用途 |
|---|---|
| \`cups-hp1010-offline.zip\` | 推荐安装包，包含安装脚本、四个 APK、校验清单和报告 |
| \`cups-2.2.12-r10.apk\` | CUPS 打印服务 |
| \`ghostscript-10.08.0-r1.apk\` | Ghostscript PDF/PostScript 渲染器 |
| \`hp1010-driver-1.0-r1.apk\` | HP LaserJet 1010 专用驱动 |
| \`luci-app-cups-1.0-r2.apk\` | LuCI 图形管理页面 |
| \`SHA256SUMS\` | 四个 APK 的 SHA-256 校验清单 |
| \`cups-hp1010-offline.zip.sha256\` | 离线 ZIP 文件本身的 SHA-256（若 Release 已提供） |
| \`BUILD-REPORT.txt\` | 构建信息 |
| \`VALIDATION-REPORT.txt\` | 软件包静态检查和验证结果 |

下载链接统一使用 GitHub 的 latest 路径，避免继续指向已经过期的旧版本：

- [CUPS APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-2.2.12-r10.apk)
- [Ghostscript APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/ghostscript-10.08.0-r1.apk)
- [HP1010 驱动 APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/hp1010-driver-1.0-r1.apk)
- [LuCI APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/luci-app-cups-1.0-r2.apk)
- [SHA256SUMS](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/SHA256SUMS)

**不要把不同 Release 的 APK、SHA256SUMS 和安装脚本混在一起。** 推荐下载 ZIP，因为安装脚本和 APK 已经由同一次离线包构建流程组合。

## 3. 离线 ZIP 包含什么

离线 ZIP 使用平铺目录结构，文件解压后直接放在同一目录，不需要再进入子目录。当前离线包构建流程会放入：

1. \`install-cups.sh\`：安装脚本。
2. \`cups-2.2.12-r10.apk\`：CUPS。
3. \`ghostscript-10.08.0-r1.apk\`：Ghostscript。
4. \`hp1010-driver-1.0-r1.apk\`：HP1010 驱动。
5. \`luci-app-cups-1.0-r2.apk\`：LuCI 页面。
6. \`SHA256SUMS\`：四个 APK 的校验清单。
7. \`BUILD-REPORT.txt\`：构建报告。
8. \`VALIDATION-REPORT.txt\`：验证报告。
9. \`OFFLINE-BUNDLE-REPORT.txt\`：离线包生成时的版本、APK 数量和校验结果记录。

ZIP 构建流程会先下载最新 Release 的四个 APK、校验清单和报告，确认四个 APK 数量正确、报告存在、验证报告包含 PASS，并执行 \`sha256sum -c SHA256SUMS\`；然后复制安装脚本并执行 \`sh -n\` 语法检查，再创建 ZIP。归档验证流程还会检查 ZIP CRC、文件清单及 ZIP 内 APK 的 SHA-256。请以最新 Release 的 Actions 运行结果和 ZIP 校验文件为准。

## 4. 推荐安装：电脑下载 ZIP，上传路由器安装

这是最稳妥的方式。路由器不需要直接从 GitHub 下载四个大型项目文件。

### 第一步：电脑下载并解压

在电脑浏览器打开：

[下载最新 cups-hp1010-offline.zip](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-hp1010-offline.zip)

使用 Windows 资源管理器或其他 ZIP 工具解压。确认目录中能看到 \`install-cups.sh\`、四个 APK 和 \`SHA256SUMS\`。

### 第二步：上传到路由器

使用 WinSCP、SFTP 或 SCP，将解压目录中的**所有文件**上传到路由器，例如：

\`/tmp/cups-hp1010-offline/\`

注意：应上传文件本身，不要只上传 ZIP，也不要多嵌套一层目录。

### 第三步：检查文件并校验 APK

SSH 登录路由器，执行：

\`\`\`sh
cd /tmp/cups-hp1010-offline
ls -lh
sha256sum -c SHA256SUMS
\`\`\`

四个 APK 都必须显示 \`OK\`。只要有一个文件显示 \`FAILED\`、缺失或无法校验，就停止安装，重新下载并上传完整 ZIP。

如果 Release 提供 \`cups-hp1010-offline.zip.sha256\`，电脑端也可以先校验 ZIP 本身。Linux/macOS 可使用：

\`\`\`sh
sha256sum -c cups-hp1010-offline.zip.sha256
\`\`\`

Windows PowerShell 可运行：

\`\`\`powershell
Get-FileHash .\\cups-hp1010-offline.zip -Algorithm SHA256
\`\`\`

将输出的 SHA256 与 Release 提供的 \`.sha256\` 文件内容比较。

### 第四步：运行安装脚本

确认校验通过后，在 SSH 中执行：

\`\`\`sh
cd /tmp/cups-hp1010-offline
sh ./install-cups.sh
\`\`\`

不要把脚本内容直接粘贴进当前 SSH shell；用 \`sh ./install-cups.sh\` 启动独立脚本进程即可。

安装脚本会：

1. 检查 root 权限及 OpenWrt 系统信息。
2. 严格检查 OpenWrt 版本、Target 和架构是否匹配。
3. 检查四个 APK 和 \`SHA256SUMS\` 是否齐全。
4. 对四个 APK 执行 SHA-256 校验。
5. 执行 \`apk update\` 更新软件源索引。
6. 使用 \`apk add\` 安装 ZIP 中的四个本地 APK，并由 apk 根据包依赖处理所需依赖。
7. 检查四个软件包是否已安装。
8. 启用并重启 \`cupsd\` 服务。

脚本使用 \`set -eu\`，遇到系统检查、校验、软件源更新或安装错误会停止。请查看完整输出，不要只凭最后一行判断成功。

## 5. “离线安装包”的网络边界

**本项目离线 ZIP 不等于完整固件依赖闭包，也不承诺在完全断网的路由器上完成安装。**

ZIP 已包含本项目发布的四个 APK、安装脚本和校验清单，因此路由器不需要再访问 GitHub 下载这些项目文件。但是安装脚本会执行 \`apk update\`，而四个 APK 的部分系统依赖由 OpenWrt 软件源提供；\`apk\` 可能仍需从与当前固件匹配的软件源下载这些依赖。

因此：

- 推荐在电脑上下载 ZIP，再通过局域网传到路由器。
- 安装时路由器仍需能访问其配置的 OpenWrt 软件源。
- 如果路由器完全不能联网，脚本中的 \`apk update\` 或依赖解析可能失败；此时不能把当前 ZIP 宣称为“完全断网可安装”。
- 不要通过删除依赖、跳过依赖检查或安装其他架构的包来绕过错误。

## 6. 四个软件包的作用和依赖

| 软件包 | 版本 | 作用 |
|---|---:|---|
| CUPS | 2.2.12-r10 | 打印调度、IPP 服务、USB backend、命令行工具及服务配置 |
| Ghostscript | 10.08.0-r1 | PDF/PostScript 解释和页面渲染；HP1010 过滤链使用 \`pxlmono\` |
| HP1010 Driver | 1.0-r1 | HP LaserJet 1010 专用 PPD、过滤器和 PCL-XL 会话序列处理 |
| LuCI App | 1.0-r2 | OpenWrt 图形管理页面 |

主要包依赖由各 APK 元数据声明，安装时由 apk 解析。HP1010 驱动依赖 CUPS、Ghostscript 和 Avahi；LuCI 页面依赖 LuCI 运行环境及打印组件。不要从其他 OpenWrt 版本或架构手动补装依赖。

HP LaserJet 1010 属于 host-based 打印机。本项目驱动使用 Ghostscript 的 \`pxlmono\` 输出路径，并通过专用过滤器处理 HP1010 所需的 PCL-XL 会话序列。它不是通用 PCL5e 驱动，也不能据此推断 HP1018、HP1020 或其他型号兼容。

## 7. 安装完成后的验证

### 检查四个软件包

\`\`\`sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    if apk info -e "$p" >/dev/null 2>&1; then
        echo "[已安装] $p"
    else
        echo "[未安装] $p"
    fi
done
\`\`\`

四个包都应显示“已安装”。

### 检查 CUPS 服务和页面

\`\`\`sh
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
\`\`\`

本机能取得 HTML 后，再从局域网电脑或手机打开：

\`http://路由器IP:631/\`

这是 CUPS 原生 Web 管理界面。

### 打开 LuCI 管理页面

登录 OpenWrt LuCI，进入：

**服务 → 打印机管理**

当前 LuCI 页面提供 CUPS 服务控制、USB 打印机发现、打印队列创建和管理、未完成任务查看与取消、错误日志查看等功能。

LuCI 管理页面与 CUPS 原生的 TCP 631 页面是两个独立入口；其中一个能打开，不代表另一个页面或打印链路也已验证。

### 检查 USB 设备与队列

\`\`\`sh
lpinfo -v
lpstat -t
logread | grep -i cups
\`\`\`

USB 设备能被系统识别、CUPS 能打开网页、队列能创建，都不等于实体打印机已经成功出纸。必须连接对应型号的打印机发送测试页，才能完成真实硬件验证。

## 8. 常见问题

### 8.1 提示系统版本或架构不匹配

检查：

\`\`\`sh
cat /etc/openwrt_release
\`\`\`

确认系统是 OpenWrt 25.12.5、\`ramips/mt7621\`、\`mipsel_24kc\`。不匹配请停止安装。

### 8.2 SHA256 校验失败或缺少文件

确认所有文件都来自同一个最新 Release，且 ZIP 已完整解压。不要把不同版本的 APK、校验清单和安装脚本混用。

### 8.3 \`apk update\` 或依赖下载失败

检查路由器 DNS、网络连通性和 \`/etc/apk/repositories\`。软件源必须与当前 OpenWrt 版本和架构匹配。修复软件源后重新执行安装脚本。

### 8.4 CUPS 页面打不开

\`\`\`sh
/etc/init.d/cupsd status
logread | grep -i cups
wget -qO- http://127.0.0.1:631/ | head
\`\`\`

如果路由器本机访问正常、其他设备无法访问，检查 LAN 网络和防火墙。不要将 TCP 631 管理端口直接暴露到公网。

### 8.5 找不到 USB 打印机

检查打印机供电、USB 线缆、USB 端口和系统设备识别。Avahi 服务记录存在不代表 USB 打印机已经连接，也不代表 mDNS/Android/Mopria 发现已经端到端验证。

### 8.6 队列正常但没有出纸

确认队列使用 HP LaserJet 1010 专用驱动，而不是 Raw 队列；检查 CUPS 错误日志、任务状态和打印机状态。不要仅凭安装成功或队列创建成功认定驱动已通过实机测试。

## 9. 验证状态与支持边界

每个 Release 的 \`BUILD-REPORT.txt\` 和 \`VALIDATION-REPORT.txt\` 是判断该版本构建及软件包检查状态的依据。报告中的静态检查不等于真实硬件打印验收。

| 项目 | 状态说明 |
|---|---|
| 四个 APK 构建和包内容检查 | 以对应 Release 的验证报告为准 |
| APK SHA-256 | 由同一 Release 的 \`SHA256SUMS\` 提供 |
| 离线 ZIP 组成和校验 | 以对应 Release 的离线包构建/验证记录为准 |
| CUPS 服务及 Web 页面 | 已在目标设备做过基础验证 |
| HP LaserJet 1010 实体打印出纸 | 不由 CI 静态检查代替，仍需实机验证 |
| Android / Mopria 发现与打印 | 仍需实际设备端到端验证 |
| 其他打印机型号 | 不在本 Release 默认支持范围内 |

## 10. 从源码构建

普通用户无需执行本节。开发者应使用匹配的 OpenWrt 25.12.5 MT7621 SDK、Target 和架构。

\`\`\`sh
./scripts/feeds update -a
./scripts/feeds install -a
make defconfig
make package/ghostscript/compile V=s -j2
make package/cups/compile V=s -j2
make package/hp1010/compile V=s -j2
make package/luci-app-cups/compile V=s -j2
\`\`\`

构建日志、包检查和发布流程由 GitHub Actions 执行。不要混用其他固件版本或其他架构的 SDK 产物。

## 11. 打印机驱动移植

当前 HP1010 驱动不能直接用于任意打印机。适配其他型号通常需要确认打印机准确型号、打印语言和数据流，准备对应 PPD 或无驱动 IPP 能力，移植过滤器和运行时依赖，并进行数据流测试及真实出纸验证。

详细说明见：[其他打印机驱动移植、修改与编译教程](docs/PRINTER_PORTING.md)。

## 12. 安全、许可证与问题反馈

- 不要将 CUPS TCP 631 管理端口暴露到 WAN/公网，只允许可信 LAN 访问。
- 仅在需要局域网发现时启用对应 Avahi/mDNS 服务。
- CUPS、Ghostscript 和各驱动组件遵守各自源码中的许可证；Ghostscript 包使用 AGPL-3.0-only，其他组件请以对应包元数据和上游许可证为准。
- 提交 Issue 时请提供路由器型号、OpenWrt 版本、Target/架构、Release 版本、安装日志、打印机准确型号、连接方式和实际测试结果。不要上传包含私人文档内容的打印数据。
