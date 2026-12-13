# MIPSLE CUPS：OpenWrt 路由器网络打印服务

[English](README_EN.md) · [源码目录](https://github.com/ywk20190318/mipsle-cups/tree/main/package) · [打印机驱动移植教程](docs/PRINTER_PORTING.md)

本项目为指定 OpenWrt 平台提供 CUPS 打印服务、Ghostscript、HP LaserJet 1010 专用驱动和 LuCI 管理界面。

> **固定归档版本：v1.0.5。** 项目已停止自动编译和自动发布。普通用户直接从本仓库根目录下载文件，不需要查找不断变化的 Release。Release v1.0.5 保留作为本次构建来源和校验记录。

## 1. 支持平台

| 项目 | 支持目标 |
|---|---|
| 路由器 | 京东云 RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | `ramips/mt7621` |
| 软件包架构 | `mipsel_24kc` |
| ABI | MIPS little-endian / musl / soft-float |
| 包管理器 | OpenWrt 25.12 的 `apk` |
| 运行权限 | root |

安装前在路由器 SSH 中检查：

```sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
apk --print-arch
```

必须匹配 OpenWrt 25.12.5、ramips/mt7621、mipsel_24kc。其他固件或架构不能直接使用这些 APK，不要强制安装。

## 2. 仓库根目录下载

以下文件均直接放在仓库根目录，点击文件名即可查看或下载。建议优先下载完整 ZIP。

### 完整离线安装包

- [cups-hp1010-offline.zip](cups-hp1010-offline.zip) — 包含四个 APK、两个 Shell 脚本、校验清单和报告。
- [cups-hp1010-offline.zip.sha256](cups-hp1010-offline.zip.sha256) — ZIP 文件本身的 SHA-256。

### 四个安装包

| 文件 | 用途 |
|---|---|
| [cups-2.2.12-r10.apk](cups-2.2.12-r10.apk) | CUPS 打印服务 |
| [ghostscript-10.08.0-r1.apk](ghostscript-10.08.0-r1.apk) | Ghostscript PDF/PostScript 渲染器 |
| [hp1010-driver-1.0-r1.apk](hp1010-driver-1.0-r1.apk) | HP LaserJet 1010 专用驱动 |
| [luci-app-cups-1.0-r2.apk](luci-app-cups-1.0-r2.apk) | LuCI 图形管理页面 |

### 安装脚本

| 文件 | 用途 |
|---|---|
| [install-cups.sh](install-cups.sh) | **一键安装脚本**：检查平台、校验四个 APK、更新软件源并安装全部组件 |
| [install-hp1010.sh](install-hp1010.sh) | 本地打印机配置脚本：在 CUPS 已安装且 HP1010 USB 连接后创建打印队列 |

### 校验和报告

- [SHA256SUMS](SHA256SUMS) — 四个 APK 的 SHA-256 清单。
- [BUILD-REPORT.txt](BUILD-REPORT.txt) — 构建来源与目标平台。
- [VALIDATION-REPORT.txt](VALIDATION-REPORT.txt) — APK 静态验证报告。
- [OFFLINE-BUNDLE-REPORT.txt](OFFLINE-BUNDLE-REPORT.txt) — ZIP 内容及校验记录。

## 3. 推荐安装：下载 ZIP 后上传路由器

1. 在电脑上下载仓库根目录的 [cups-hp1010-offline.zip](cups-hp1010-offline.zip)，解压。
2. 使用 WinSCP、SFTP 或 SCP，将解压出的**全部文件**上传到路由器，例如 `/tmp/cups-hp1010-offline/`。
3. SSH 登录路由器，检查并校验 APK：

```sh
cd /tmp/cups-hp1010-offline
sha256sum -c SHA256SUMS
```

四个 APK 必须全部显示 `OK`。如有缺失或校验失败，停止安装并重新下载。

4. 运行一键安装脚本：

```sh
sh ./install-cups.sh
```

脚本会检查 root 权限、OpenWrt 版本、Target 和架构；校验四个 APK；执行 `apk update`；通过 `apk add` 安装本地 APK 和所需依赖；最后检查软件包并启用/重启 CUPS 服务。

### 可选：创建 HP1010 打印队列

完成 CUPS 安装后，连接并开启 HP LaserJet 1010，执行：

```sh
sh ./install-hp1010.sh
```

此脚本只负责发现 USB 打印机并创建 CUPS 队列，不会代替前面的软件包安装步骤。它要求 CUPS 命令、HP1010 PPD 和 USB 打印机已经就绪。

## 4. 离线包的网络边界

**ZIP 包含本项目的四个 APK 和安装脚本，但不是完整 OpenWrt 依赖闭包，不承诺完全断网安装。**

安装脚本会执行 `apk update`，部分系统依赖由 OpenWrt 软件源提供。因此：
- 可以先在电脑下载项目文件，再通过局域网传到路由器。
- 安装阶段路由器仍需访问与当前固件匹配的 OpenWrt 软件源。
- 完全断网时，软件源更新或依赖解析可能失败。
- 不要通过跳过依赖检查、删除依赖或安装其他架构的软件包来绕过错误。

## 5. 软件包说明

| 软件包 | 版本 | 作用 |
|---|---:|---|
| CUPS | 2.2.12-r10 | 打印调度、IPP 服务、USB backend、命令行工具及服务配置 |
| Ghostscript | 10.08.0-r1 | PDF/PostScript 解释和页面渲染 |
| HP1010 Driver | 1.0-r1 | HP LaserJet 1010 专用 PPD、过滤器和 PCL-XL 会话处理 |
| LuCI App | 1.0-r2 | OpenWrt 图形管理页面 |

HP LaserJet 1010 属于 host-based 打印机。本项目驱动使用 Ghostscript 的 `pxlmono` 输出路径，并通过专用过滤器处理 HP1010 所需的 PCL-XL 会话序列。不能据此推断 HP1018、HP1020 或其他型号兼容。

## 6. 安装后检查

检查软件包：

```sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    apk info -e "$p" >/dev/null 2>&1 && echo "[已安装] $p" || echo "[未安装] $p"
done
```

检查服务和 CUPS 原生页面：

```sh
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
```

局域网浏览器可访问 `http://路由器IP:631/`。LuCI 管理入口为 **服务 → 打印机管理**。LuCI 管理页面与 CUPS 原生 TCP 631 页面是两个独立入口。

检查 USB 和队列：

```sh
lpinfo -v
lpstat -t
logread | grep -i cups
```

CI 的 APK 静态验证不能代替 HP1010 实体打印出纸测试，也不能证明 Android/Mopria 发现和打印已端到端通过。真实打印仍需连接打印机实测。

## 7. 项目状态与维护方式

- 当前归档版本：**v1.0.5**。
- 自动 SDK 编译、自动版本递增和自动 Release 发布已关闭。
- 根目录中的 APK、ZIP、脚本、校验清单和报告作为固定下载归档。
- 后续如需更新软件包，将由维护者明确发起构建、验证和归档，不会因普通文档或源码提交自动生成新版本。

## 8. 从源码构建

普通用户无需构建。开发者应使用匹配的 OpenWrt 25.12.5 MT7621 SDK、Target 和架构。构建入口及依赖定义位于 `.github/workflows/sdk-bootstrap.yml` 与 `package/`。自动构建已关闭；需要构建时只能手动触发工作流。

## 9. 打印机驱动移植

当前 HP1010 驱动不能直接用于任意打印机。适配其他型号需要确认打印机准确型号、打印语言和数据流，准备对应 PPD 或 IPP 能力，移植过滤器和运行时依赖，并进行数据流测试及真实出纸验证。

详细说明：[其他打印机驱动移植、修改与编译教程](docs/PRINTER_PORTING.md)。

## 10. 安全、许可证与问题反馈

- 不要将 CUPS TCP 631 管理端口暴露到 WAN/公网，只允许可信 LAN 访问。
- 仅在需要局域网发现时启用 Avahi/mDNS 服务。
- CUPS、Ghostscript 和驱动组件遵守各自源码许可证；请以对应包元数据和上游许可证为准。
- 提交 Issue 时请提供路由器型号、OpenWrt 版本、Target/架构、归档版本、安装日志和打印机准确型号。不要上传包含私人文档内容的打印数据。
