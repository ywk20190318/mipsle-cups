# MIPSLE CUPS：OpenWrt 路由器网络打印服务

[English](README_EN.md) · [源码目录](package/) · [打印机驱动移植教程](docs/PRINTER_PORTING.md)

本项目为指定 OpenWrt 平台提供 CUPS、Ghostscript、HP LaserJet 1010 专用驱动和 LuCI 管理界面。

> **固定归档版本：v1.0.5。** 自动 SDK 编译和自动 Release 发布已关闭。普通用户直接从本仓库根目录下载固定文件；Release v1.0.5 保留作为本次构建来源和验证记录。

## 1. 支持平台

| 项目 | 目标 |
|---|---|
| 路由器 | 京东云 RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | `ramips/mt7621` |
| 架构 | `mipsel_24kc` |
| ABI | MIPS little-endian / musl / soft-float |
| 包管理器 | OpenWrt 25.12 `apk` |

安装前检查：

```sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
apk --print-arch
```

必须匹配上述版本、Target 和架构；不匹配时不要强制安装。

## 2. 仓库根目录下载

所有文件均直接放在仓库根目录。推荐下载完整 ZIP。

**完整安装包**
- [cups-hp1010-offline.zip](cups-hp1010-offline.zip) — 四个 APK、两个 Shell 脚本、校验清单和报告。
- [cups-hp1010-offline.zip.sha256](cups-hp1010-offline.zip.sha256) — ZIP 本身的 SHA-256。

**四个 APK**
| 文件 | 用途 |
|---|---|
| [cups-2.2.12-r10.apk](cups-2.2.12-r10.apk) | CUPS 打印服务 |
| [ghostscript-10.08.0-r1.apk](ghostscript-10.08.0-r1.apk) | PDF/PostScript 渲染 |
| [hp1010-driver-1.0-r1.apk](hp1010-driver-1.0-r1.apk) | HP LaserJet 1010 驱动 |
| [luci-app-cups-1.0-r2.apk](luci-app-cups-1.0-r2.apk) | LuCI 管理页面 |

**安装脚本**
| 文件 | 用途 |
|---|---|
| [install-cups.sh](install-cups.sh) | **一键安装脚本**：检查平台、校验 APK、安装全部组件 |
| [install-hp1010.sh](install-hp1010.sh) | 本地打印机配置脚本：CUPS 安装完成后创建 HP1010 队列 |

**校验和报告**
- [SHA256SUMS](SHA256SUMS)：四个 APK 的 SHA-256。
- [BUILD-REPORT.txt](BUILD-REPORT.txt)：构建来源与平台。
- [VALIDATION-REPORT.txt](VALIDATION-REPORT.txt)：APK 静态验证报告。
- [OFFLINE-BUNDLE-REPORT.txt](OFFLINE-BUNDLE-REPORT.txt)：ZIP 内容与校验记录。

## 3. 推荐安装步骤

1. 电脑下载 [cups-hp1010-offline.zip](cups-hp1010-offline.zip) 并解压。
2. 使用 WinSCP、SFTP 或 SCP 将解压出的全部文件上传到路由器，例如 `/tmp/cups-hp1010-offline/`。
3. SSH 登录并校验：

```sh
cd /tmp/cups-hp1010-offline
sha256sum -c SHA256SUMS
```

四个 APK 必须全部显示 `OK`，否则停止安装。

4. 执行一键安装：

```sh
sh ./install-cups.sh
```

脚本检查 root、OpenWrt 版本、Target、架构和 APK 校验，然后执行 `apk update`、安装本地 APK 及其依赖，并检查服务。

### 可选：创建 HP1010 打印队列

CUPS 安装完成、HP LaserJet 1010 已连接并开机后执行：

```sh
sh ./install-hp1010.sh
```

该脚本只负责发现 USB 打印机并创建 CUPS 队列，不负责安装软件包。

## 4. 离线包的网络边界

**ZIP 包含本项目四个 APK 和脚本，但不是完整 OpenWrt 依赖闭包，不保证完全断网安装。** 安装脚本会执行 `apk update`，部分系统依赖仍由匹配当前固件的 OpenWrt 软件源提供。因此安装阶段路由器仍需访问对应软件源。不要跳过依赖检查或安装其他架构的软件包。

## 5. 软件包与支持边界

| 软件包 | 版本 | 作用 |
|---|---:|---|
| CUPS | 2.2.12-r10 | 打印调度、IPP、USB backend 和服务 |
| Ghostscript | 10.08.0-r1 | PDF/PostScript 解释与渲染 |
| HP1010 Driver | 1.0-r1 | HP1010 专用 PPD、过滤器及 PCL-XL 会话处理 |
| LuCI App | 1.0-r2 | OpenWrt 图形管理页面 |

HP LaserJet 1010 属于 host-based 打印机。该驱动使用 Ghostscript `pxlmono` 输出路径及专用过滤器；不代表 HP1018、HP1020 或其他型号兼容。

## 6. 安装后检查

```sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    apk info -e "$p" >/dev/null 2>&1 && echo "[已安装] $p" || echo "[未安装] $p"
done
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
lpinfo -v
lpstat -t
```

CUPS 原生管理页面：`http://路由器IP:631/`。LuCI 入口：**服务 → 打印机管理**。两者是独立入口。

CI 静态验证不等于 HP1010 实体出纸测试，也不代表 Android/Mopria 发现和打印已端到端验证；真实打印仍需实机测试。

## 7. 项目维护状态

- 当前固定归档：**v1.0.5**。
- 自动 SDK 编译、自动版本递增和自动 Release 发布已关闭。
- 根目录 APK、ZIP、脚本、校验清单和报告是固定下载归档。
- 后续更新须由维护者明确手动构建、验证和归档；普通源码或文档提交不会自动生成新版本。

## 8. 源码与驱动移植

源码和包定义位于 [package/](package/)；SDK 工作流仅可手动触发。驱动移植须确认准确型号、打印语言、数据流、PPD/IPP 能力和运行时依赖，并完成真实出纸验证。详见[打印机驱动移植教程](docs/PRINTER_PORTING.md)。

## 9. 安全、许可证与问题反馈

- 不要将 TCP 631 管理端口暴露到公网，只允许可信 LAN 访问。
- 仅在需要局域网发现时启用 Avahi/mDNS。
- 各组件遵守对应上游许可证，以包元数据和源码许可证为准。
- 提交问题请附路由器型号、固件版本、架构、归档版本、安装日志和打印机准确型号；不要上传私人打印文档。
