# MIPSLE CUPS：OpenWrt 路由器网络打印服务

[English](README_EN.md) · [Releases 下载](https://github.com/ywk20190318/mipsle-cups/releases) · [其他打印机移植教程](docs/PRINTER_PORTING.md)

这是一个独立的 OpenWrt 软件包项目，为 **京东云 RE-SP-01B（MediaTek MT7621）** 构建 MIPS little-endian（MIPSLE）打印服务组件。目标平台为 OpenWrt 25.12.5、`ramips/mt7621`、`mipsel_24kc`、musl soft-float。

> **重要状态说明：** 项目现包含四个 APK：CUPS、Ghostscript、HP1010 驱动和 LuCI 图形管理界面。SDK 构建及界面静态检查由 GitHub Actions 验证；CI 还包含 HP1010 PCL-XL 注入器的主机端测试。由于尚未连接真实 HP LaserJet 1010 完成出纸测试，本项目不宣称该型号已经通过真实硬件验收。其他打印机也不能仅凭安装这些包就认为受支持。

## 下载

请从 [GitHub Releases](https://github.com/ywk20190318/mipsle-cups/releases) 下载对应版本的四个 APK：

| 软件包 | 用途 |
|---|---|
| `cups-2.2.12-r1.apk` | CUPS 打印服务、IPP 服务端、USB 后端和命令行工具 |
| `ghostscript-10.08.0-r1.apk` | PDF/PostScript 解释器；本项目 HP1010 过滤链使用其 `pxlmono` 输出设备 |
| `hp1010-driver-1.0-r1.apk` | HP LaserJet 1010 专用 PPD、过滤器和 PCL-XL 会话序列注入器 |
| `luci-app-cups` | LuCI 打印机管理页面：USB 设备发现、队列增删/启停、任务取消、服务控制和日志查看 |

Release 同时提供 `SHA256SUMS` 校验文件。安装前请核对校验值，并确认设备架构为 `mipsel_24kc`。这些包不是通用的 OpenWrt 所有架构版本。

## 项目组件

- **CUPS 2.2.12**：打印调度、IPP、USB backend、命令行工具和 procd 服务脚本。
- **Ghostscript 10.08.0**：PDF/PostScript 渲染；为 HP1010 的 PXL 兼容方案提供 `pxlmono`。
- **HP1010 Driver 1.0**：HP LaserJet 1010 的 PPD、Ghostscript 调用包装器，以及在 PCL-XL 数据流中插入特定 8 字节会话序列的过滤器。
- **LuCI CUPS 管理界面**：安装后在 LuCI 的“服务 → 打印机管理”中操作，无需直接使用命令行管理常见任务。
- **Avahi 服务记录**：用于在局域网发布共享 IPP 队列的 DNS-SD 服务信息。是否能被 Android/Mopria 正确发现，仍需在实际网络环境验证。

## 适用范围与限制

| 项目 | 说明 |
|---|---|
| 目标设备 | 京东云 RE-SP-01B / MediaTek MT7621 |
| 目标架构 | OpenWrt `ramips/mt7621`，`mipsel_24kc` |
| 系统 ABI | MIPS little-endian、musl、soft-float |
| OpenWrt | 25.12.5 SDK |
| HP 型号 | HP LaserJet 1010（不是 1018/1020） |
| 真实打印验证 | 尚未完成；需要连接实际打印机测试 |
| Android / Mopria | 已准备 Avahi 服务记录；尚未完成端到端验证 |

HP LaserJet 1010 是 host-based 打印机，不能把普通 PCL5e 驱动或其他相近型号的驱动直接当作兼容驱动。当前方案采用 Ghostscript `pxlmono` 加 HP1010 专用 PCL-XL 会话序列处理。不要把 HP LaserJet 1018/1020 的驱动支持情况套用到 1010。

## 一键安装（推荐）

当前版本：[v1.0.0 Release](https://github.com/ywk20190318/mipsle-cups/releases/tag/v1.0.0)。安装脚本：[scripts/install-cups.sh](scripts/install-cups.sh)。

在路由器 SSH 中以 root 执行：

```sh
URLS='https://raw.githubusercontent.com/ywk20190318/mipsle-cups/main/scripts/install-cups.sh https://ghfast.top/https://raw.githubusercontent.com/ywk20190318/mipsle-cups/main/scripts/install-cups.sh https://gh-proxy.com/https://raw.githubusercontent.com/ywk20190318/mipsle-cups/main/scripts/install-cups.sh https://ghproxy.net/https://raw.githubusercontent.com/ywk20190318/mipsle-cups/main/scripts/install-cups.sh'; for u in $URLS; do wget -q -T 30 -O /tmp/install-cups.sh "$u" && [ -s /tmp/install-cups.sh ] && grep -q '^#!/bin/sh$' /tmp/install-cups.sh && break; done; [ -s /tmp/install-cups.sh ] && grep -q '^#!/bin/sh$' /tmp/install-cups.sh && sh /tmp/install-cups.sh
```

安装器仅适用于 OpenWrt 25.12.5、`ramips/mt7621`、`mipsel_24kc`。它会下载四个 APK，使用脚本内固定的官方 SHA256 校验后才安装，并从系统软件源解析运行时依赖。路由器需能访问 OpenWrt 软件源。脚本仅在 `/tmp/cups-install` 下载文件，不格式化存储设备，也不写入 `/dev/mtd*`。

### GitHub 下载代理地址

脚本按顺序尝试 GitHub 直连，以及以下第三方下载代理：

- GHFast：`https://ghfast.top/`
- GH-Proxy：`https://gh-proxy.com/`
- GHProxy：`https://ghproxy.net/`

代理不是 GitHub 官方服务，可能因地区、限流或运营状态而暂时不可用；脚本会自动回退。无论使用哪条线路，APK 均须通过固定 SHA256 校验。不要通过公共代理传递私有仓库凭据。

**安全与测试说明：** 不要从 WAN 暴露 CUPS TCP 631。构建和哈希校验通过不代表真实打印已验证；HP LaserJet 1010 出纸和 Android/Mopria 发现仍需实机测试。

## 安装概览

1. 从 Releases 下载四个 APK 和校验文件。
2. 将 APK 传到路由器，先核对 SHA256。
3. 使用 OpenWrt 25.12 的 `apk` 安装，并处理软件源中的运行时依赖。
4. 在 LuCI“服务 → 打印机管理”打开页面，确认 CUPS 服务状态和 USB 设备列表。
5. 选择 USB 设备和驱动类型，创建打印队列；也可在页面中启停、删除队列及取消任务。
6. 先打印简单 PDF，再测试多页 PDF；观察 CUPS error_log 和打印机面板/指示灯。
7. 最后才验证局域网 IPP、Avahi/mDNS 和 Android 系统打印服务。

**不要从 WAN 暴露 TCP 631。** CUPS 管理界面和 IPP 服务应限制在可信 LAN；mDNS 也只应在需要的局域网接口发布。

具体安装检查命令和故障排查请查看 [打印机移植与编译教程](docs/PRINTER_PORTING.md)。

## 为其他打印机编译或修改驱动

这三个 APK 并不包含其他型号的打印机驱动。移植新型号时，通常需要为该型号单独准备：

1. 准确型号及打印语言/数据流资料（PCL、PostScript、PCL-XL、PWG Raster、URF、厂商私有语言等）。
2. 对应的 PPD（传统 CUPS 驱动）或无驱动打印所需的 IPP Everywhere/PWG Raster 能力。
3. 必要的过滤器/渲染器，以及它们的运行时依赖。
4. USB 或网络传输 backend URI、设备权限和队列配置。
5. 自动化样本测试与真实设备出纸验证。

请从 [docs/PRINTER_PORTING.md](docs/PRINTER_PORTING.md) 开始。教程说明如何添加新的 OpenWrt package、修改 PPD/filter、调整依赖、将测试纳入 GitHub Actions，以及判断哪些打印机适合复用现有 Ghostscript 路径。不要仅替换 PPD 的型号名称就宣称驱动完成。

## 从源码构建

仓库的 GitHub Actions 工作流会下载并校验 OpenWrt 25.12.5 官方 MT7621 SDK，然后交叉编译 CUPS、Ghostscript 和 HP1010 驱动。可在 GitHub 仓库的 **Actions** 页面查看日志和构建产物。

本地构建的基本方式是在匹配的官方 SDK 中放入 `package/` 下的包目录，然后运行：

```sh
make defconfig
make package/ghostscript/compile V=s -j2
make package/cups/compile V=s -j2
make package/hp1010/compile V=s -j2
make package/luci-app-cups/compile V=s -j2
```

不同 OpenWrt 分支、架构、libc/ABI 和包管理格式不可混用。切换目标平台时，必须重新下载对应 SDK 并重新编译全部依赖。

## 许可与贡献

请分别遵守 CUPS、Ghostscript、驱动过滤器及第三方组件各自的上游许可证。Ghostscript 使用 AGPL-3.0-only；CUPS 和 HP1010 过滤器的许可证信息以各自源码/包元数据为准。提交新型号支持时，请提供打印机准确型号、数据流依据、PPD/filter、依赖说明和可复现的测试样本。

欢迎通过 GitHub Issues 提交型号适配请求、构建问题和测试结果。
