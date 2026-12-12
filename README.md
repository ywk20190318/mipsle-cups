# MIPSLE CUPS：OpenWrt 路由器网络打印服务

[English](README_EN.md) · [v1.0.2 Release 下载](https://github.com/ywk20190318/mipsle-cups/releases/tag/v1.0.2) · [全部 Releases](https://github.com/ywk20190318/mipsle-cups/releases) · [其他打印机移植教程](docs/PRINTER_PORTING.md)

本项目为指定 OpenWrt 平台提供 CUPS 打印服务、Ghostscript、HP LaserJet 1010 驱动和 LuCI 管理界面。**普通用户建议直接下载 Release 中的完整离线 ZIP 安装包**，不要逐个寻找 APK，也不要从源码自行编译。

> **当前正式版本：v1.0.2。** 本 README 按该 Release 的实际资产编写。请勿把这些 APK 用于其他 CPU 架构、OpenWrt 版本或 libc/ABI 环境。

## 1. 适用设备与系统要求

| 项目 | 要求 |
|---|---|
| 目标设备 | 京东云 RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt 版本 | 25.12.5 |
| Target | `ramips/mt7621` |
| Package architecture | `mipsel_24kc` |
| ABI | MIPS little-endian、musl、soft-float |
| 安装权限 | root |
| 包管理器 | OpenWrt 25.12 的 `apk` |

安装前在路由器 SSH 中检查系统信息：

```sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
```

预期对应值为：

- `DISTRIB_RELEASE='25.12.5'`
- `DISTRIB_TARGET='ramips/mt7621'`
- `DISTRIB_ARCH='mipsel_24kc'`

**如果版本、Target 或架构不一致，请停止安装。** 不能因为设备同样使用 MIPS CPU，就认为 APK 可以通用。不要将本项目包安装到 aarch64、arm、x86、其他 MIPS ABI 或不同 OpenWrt 分支。

## 2. 下载 v1.0.2

### 首选：完整离线安装包

<https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/cups-hp1010-offline.zip>

[打开 v1.0.2 Release 页面](https://github.com/ywk20190318/mipsle-cups/releases/tag/v1.0.2)

离线 ZIP 将安装所需的项目文件放在一起，包含：

- `install-cups.sh`：安装脚本
- `cups-2.2.12-r10.apk`：CUPS 打印服务
- `ghostscript-10.08.0-r1.apk`：Ghostscript
- `hp1010-driver-1.0-r1.apk`：HP LaserJet 1010 驱动
- `luci-app-cups-1.0-r2.apk`：LuCI 管理界面
- `SHA256SUMS`：APK 文件 SHA-256 校验清单

推荐在电脑上下载 ZIP 并解压，再把解压后**上述文件全部放进路由器上的同一个目录**。这样不依赖路由器是否预装 ZIP 解压工具，也避免路由器直接下载大文件时出现网络中断。

### 单独下载文件（备用）

只有在无法使用 ZIP 时，才建议从同一个 v1.0.2 Release 单独下载以下文件：

| 文件 | 版本 | 下载 |
|---|---:|---|
| CUPS | 2.2.12-r10 | [APK](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/cups-2.2.12-r10.apk) |
| Ghostscript | 10.08.0-r1 | [APK](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/ghostscript-10.08.0-r1.apk) |
| HP1010 驱动 | 1.0-r1 | [APK](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/hp1010-driver-1.0-r1.apk) |
| LuCI 管理界面 | 1.0-r2 | [APK](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/luci-app-cups-1.0-r2.apk) |
| SHA-256 清单 | — | [SHA256SUMS](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/SHA256SUMS) |
| 安装脚本 | — | [install-cups.sh](https://raw.githubusercontent.com/ywk20190318/mipsle-cups/main/scripts/install-cups.sh) |

**单独下载时，四个 APK、`SHA256SUMS` 和 `install-cups.sh` 必须放在同一个目录。** 不要混用其他 Release 的 APK、校验文件或脚本。

Release 还提供 [构建报告](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/BUILD-REPORT.txt) 和 [验证报告](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/VALIDATION-REPORT.txt)，可用于查看本次构建及包检查记录。

## 3. 推荐安装方法：电脑下载，路由器离线安装

### 第一步：下载并解压

在电脑浏览器打开：

<https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.2/cups-hp1010-offline.zip>

下载后在电脑上解压。确认解压目录中能看到四个 APK、`SHA256SUMS` 和 `install-cups.sh`。

### 第二步：上传到路由器

使用 WinSCP、SFTP 或 SCP，将解压目录中的文件上传到路由器，例如：

`/tmp/cups-hp1010-offline/`

注意：应上传文件本身，确保它们直接位于该目录，而不是多嵌套一层目录。

### 第三步：SSH 校验文件

以 root 登录路由器，执行：

```sh
cd /tmp/cups-hp1010-offline
ls -lh
sha256sum -c SHA256SUMS
```

校验清单中的每一项都应显示 `OK`。如果出现 `FAILED`、文件缺失或找不到 `SHA256SUMS`，不要继续安装；请重新下载或上传对应文件。

### 第四步：执行安装脚本

确认校验通过后执行：

```sh
sh ./install-cups.sh
```

脚本会依次执行以下工作：

1. 检查是否以 root 身份运行。
2. 检查是否为 OpenWrt，以及系统版本、Target 和架构是否匹配。
3. 检查四个 APK 和 `SHA256SUMS` 是否齐全。
4. 再次校验 APK 的 SHA-256。
5. 更新 APK 软件源索引。
6. 使用 OpenWrt `apk` 安装四个本地 APK，并由包管理器处理依赖。
7. 检查四个软件包是否已安装。
8. 启用并重启 `cupsd` 服务（如果服务脚本存在）。

安装脚本会在校验或系统检查失败时停止。请阅读完整终端输出；不要只凭最后一行判断安装成功。

### 关于“离线安装”的重要说明

离线 ZIP 的作用是把**本项目的四个 APK、安装脚本和校验清单**集中提供，避免在路由器上逐个从 GitHub 下载这些文件。

但这不等于路由器完全不需要网络：安装脚本会执行 `apk update`，而 `apk add` 仍可能需要从设备已配置的 OpenWrt 软件源下载这些 APK 未内置的系统依赖。因此：

- 建议先在电脑下载 ZIP，再上传到路由器；项目文件本身不依赖路由器访问 GitHub。
- 路由器仍应能访问其配置的软件源，以便更新索引和获取缺少的依赖。
- 如果出现 DNS、TLS、连接超时或依赖包下载失败，先检查路由器的软件源和网络连通性，再重试安装。
- 不要通过删除依赖、强制跳过依赖检查或混装其他架构 APK 来绕过错误。

## 4. 安装完成后的检查

### 检查软件包

```sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    if apk info -e "$p" >/dev/null 2>&1; then
        echo "[已安装] $p"
    else
        echo "[未安装] $p"
    fi
done
```

四个包都应显示“已安装”。

### 检查 CUPS Web 页面

在路由器本机执行：

```sh
wget -qO- http://127.0.0.1:631/ | head
```

如果服务正常，应能取得 CUPS 首页 HTML。然后在局域网电脑或手机浏览器打开：

`http://路由器IP:631/`

这是 CUPS 原生 Web 管理界面。

### 打开 LuCI 管理页面

登录 OpenWrt LuCI，在菜单中进入：

**服务 → 打印机管理**

该页面用于查看 USB 打印设备、管理打印队列、启停打印机、查看和取消打印任务，以及查看服务和日志信息。

LuCI 管理页面与 CUPS 原生的 TCP 631 页面是两个不同入口；一个能打开不代表另一个的语言、页面或功能状态也相同。

## 5. 项目组件与用途

| 组件 | 作用 |
|---|---|
| CUPS 2.2.12-r10 | 打印调度服务、IPP 服务端、USB backend、命令行工具和服务脚本 |
| Ghostscript 10.08.0-r1 | PDF/PostScript 解释与页面渲染；HP1010 过滤链使用其 `pxlmono` 输出设备 |
| HP1010 Driver 1.0-r1 | HP LaserJet 1010 专用 PPD、过滤器及 PCL-XL 会话序列处理组件 |
| LuCI App 1.0-r2 | OpenWrt LuCI 图形管理页面 |
| Avahi 服务记录 | 用于在局域网发布共享 IPP 队列的 DNS-SD 服务信息 |

HP LaserJet 1010 属于 host-based 打印机。本项目驱动方案采用 Ghostscript `pxlmono` 输出及 HP1010 专用 PCL-XL 会话序列处理，不应将其与普通 PCL5e 驱动混为一谈。

## 6. 添加打印机与打印测试

1. 将打印机通过 USB 连接到路由器。
2. 在 LuCI“服务 → 打印机管理”页面检查是否能发现 USB 设备。
3. 确认设备识别结果与实际打印机型号一致，再创建打印队列并选择对应驱动。
4. 检查队列是否启用，确认 CUPS 服务正常运行。
5. 先发送简单的单页 PDF 测试，再逐步测试多页文档。
6. 如不能打印，检查 CUPS 错误日志、USB 设备识别、队列状态及打印机指示灯。

**不要仅凭驱动安装成功或队列创建成功，就认定打印机已经能够正常出纸。** 真实打印需要连接对应型号的实体设备验证。

## 7. 常见问题排查

### 7.1 提示系统版本或架构不匹配

检查：

```sh
cat /etc/openwrt_release
```

本 Release 只针对 OpenWrt 25.12.5、`ramips/mt7621`、`mipsel_24kc`。其他版本或架构请勿强行安装。

### 7.2 SHA256 校验失败

确认 APK 与 `SHA256SUMS` 全部来自同一个 v1.0.2 Release，并重新上传。不要编辑 APK 文件，也不要用其他版本的校验清单。

### 7.3 安装时提示依赖无法下载

离线 ZIP 已包含本项目四个 APK，但不会替代 OpenWrt 软件源中的所有基础系统依赖。检查：

- 路由器是否能正常解析域名并访问软件源；
- `/etc/apk/repositories` 是否配置为当前固件对应的软件源；
- 软件源是否与当前 OpenWrt 版本和架构匹配；
- 是否存在 TLS、证书、网络超时或临时镜像站故障。

修复软件源连通性后，再执行安装脚本。不要从其他架构或其他 OpenWrt 版本下载依赖包。

### 7.4 CUPS 首页无法打开

先在路由器本机检查：

```sh
wget -qO- http://127.0.0.1:631/ | head
```

如果本机也无法取得页面，检查服务和系统日志：

```sh
/etc/init.d/cupsd restart
logread | grep -i cups
```

如果本机访问正常、其他设备无法访问，则进一步检查 LAN 防火墙规则、路由和客户端网络。不要为了测试而将 TCP 631 暴露到公网。

### 7.5 能打开页面，但找不到 USB 打印机

检查 USB 连接、供电、线缆和设备是否被系统识别。CUPS 页面可访问并不代表 USB backend 已识别打印机；Avahi 服务记录存在也不代表物理打印机已连接。

### 7.6 队列正常，但打印没有出纸

确认选择了正确型号和驱动，检查任务状态与 CUPS 日志。HP LaserJet 1010、1018、1020 不是可以随意互换驱动的同一型号；不要仅修改 PPD 中的型号名称来宣称兼容。

## 8. 网络安全建议

- 不要把 CUPS TCP 631 管理端口直接暴露到 WAN 或公网。
- CUPS 管理页面和 IPP 服务建议只允许可信 LAN 访问。
- 仅在确实需要局域网自动发现时启用相应 Avahi/mDNS 广播。
- 不要将打印机管理界面开放给不可信网络。

## 9. 支持范围与验证状态

| 项目 | 当前状态 |
|---|---|
| v1.0.2 Release 四个 APK | 已发布 |
| 离线 ZIP、SHA256SUMS | 已发布 |
| SDK 构建及包内容检查 | 见 Release 构建报告和验证报告 |
| CUPS 服务启动及 Web 页面 | 已在目标设备进行过基础验证 |
| HP LaserJet 1010 真实硬件出纸 | 尚未完成最终实机验收 |
| Android / Mopria 发现与完整打印链路 | 尚未完成端到端验证 |
| 其他打印机型号 | 不在本 Release 的默认支持承诺范围内 |

CI 构建通过、APK 校验通过或 Web 页面能够打开，都不能替代连接实体打印机后的完整打印测试。项目不会据此宣称 HP LaserJet 1010 已完成真实出纸验收。

## 10. 为其他打印机移植驱动

当前四个 APK 不包含任意型号的打印机驱动。适配新型号通常需要：

1. 确认准确型号及其打印语言/数据流（PCL、PostScript、PCL-XL、PWG Raster、URF 或厂商私有格式）。
2. 准备对应 PPD，或确认设备支持 IPP Everywhere 等无驱动打印方式。
3. 准备所需过滤器、渲染器和运行时依赖。
4. 确认 USB 或网络 backend URI、设备权限和队列配置。
5. 编写可重复的样本测试，并进行真实设备出纸验证。

请从 [打印机移植与编译教程](docs/PRINTER_PORTING.md) 开始。不要只替换 PPD 的型号名称就宣称驱动移植完成。

## 11. 从源码构建

仓库 GitHub Actions 使用匹配的 OpenWrt 25.12.5 MT7621 SDK 构建 CUPS、Ghostscript、HP1010 驱动和 LuCI 包。构建日志及产物可在仓库的 **Actions** 页面查看。

在匹配的 SDK 环境中，基本编译命令如下：

```sh
make defconfig
make package/ghostscript/compile V=s -j2
make package/cups/compile V=s -j2
make package/hp1010/compile V=s -j2
make package/luci-app-cups/compile V=s -j2
```

构建时必须使用匹配的 SDK、Target、架构和 ABI。切换 OpenWrt 分支或目标平台时，应重新准备对应 SDK 并重新构建依赖，不要混用不同固件的预编译包。

## 12. 许可证、问题反馈与贡献

请分别遵守 CUPS、Ghostscript、HP1010 驱动过滤器及第三方组件各自的上游许可证。Ghostscript 使用 AGPL-3.0-only；其他组件的许可证信息以各自源码和包元数据为准。

欢迎通过 GitHub Issues 提交构建问题、设备识别问题、打印测试结果和新型号适配请求。提交问题时请尽量提供：

- 路由器型号、OpenWrt 版本、Target 和架构；
- 使用的 Release 版本及 APK 文件名；
- 完整安装错误或 CUPS 日志；
- 打印机准确型号、连接方式和测试文件类型；
- 已执行的排查步骤及实际结果。
