# 其他打印机驱动移植、修改与编译教程

[English guide](PRINTER_PORTING_EN.md) · [项目主页](../README.md)

本文面向 OpenWrt 25.12.x、CUPS 和 MT7621 MIPSLE。示例以本仓库的包结构为基础。**HP1010 的过滤器只适用于其特定数据流，不能直接用于其他打印机。**

## 1. 先确认打印机需要哪一种驱动

在写代码前，先确认打印机的准确型号（包括后缀）、USB VID/PID、支持的打印语言、接口类型，以及厂商/上游驱动的许可。

常见情况：

| 打印机类型 | 通常的处理方式 | 注意事项 |
|---|---|---|
| IPP Everywhere / AirPrint / Mopria | 尽量使用无驱动 IPP 打印 | 确认设备实际声明支持的格式、URF/PWG Raster 等能力 |
| PCL 5e / PCL 6(PCL-XL) | 使用匹配版本的 PCL 过滤器或生成器 | PCL 5e 与 PCL-XL 不是同一种数据流 |
| PostScript | 可直接提交 PostScript，或用 Ghostscript 转换 | 确认打印机确实支持 PostScript |
| 厂商私有语言 / host-based | 移植厂商过滤器或逆向/复现其公开数据流 | 不能用相近型号驱动替代；需核实许可 |
| 旧式专有 USB 打印机 | 可能需要特定 USB 过滤器和固件 | USB 能识别不代表能打印 |

可参考 OpenPrinting 数据库、打印机手册、厂商驱动包和上游驱动项目。记录证据来源，不要只根据商品页面或型号相似度判断。

## 2. 了解本仓库的包结构

```text
package/
  cups/          # CUPS 服务、配置、init 脚本
  ghostscript/   # PDF/PostScript 渲染器
  hp1010/        # HP1010 专用 PPD 和过滤器
```

新驱动建议使用独立目录，例如 `package/myprinter/`，不要把无关型号的逻辑塞进 `hp1010-driver`。

典型包至少需要：

- `Makefile`：版本、源码、许可证、依赖、编译和安装规则。
- `files/*.ppd`：传统 CUPS PPD（若该驱动需要）。
- `files/filter`：输入格式到打印机原生数据流的过滤器。
- `src/`：需要交叉编译的 C/C++ 代码。
- `tests/`：已知输入/输出样本、边界条件和回归测试。

## 3. 新建 OpenWrt package

下面是结构示例，不是可直接编译的通用驱动。请按真实上游源码、构建系统和依赖修改：

```make
include $(TOPDIR)/rules.mk

PKG_NAME:=myprinter-driver
PKG_VERSION:=1.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/myprinter-driver
  SECTION:=utils
  CATEGORY:=Utilities
  SUBMENU:=Printing
  TITLE:=My Printer CUPS driver
  DEPENDS:=+cups +my-runtime-library
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \\
		-o $(PKG_BUILD_DIR)/my-filter src/my-filter.c
endef

define Package/myprinter-driver/install
	$(INSTALL_DIR) $(1)/usr/lib/cups/filter
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/my-filter $(1)/usr/lib/cups/filter/my-filter
	$(INSTALL_DIR) $(1)/usr/share/cups/model
	$(INSTALL_DATA) ./files/MyPrinter.ppd $(1)/usr/share/cups/model/MyPrinter.ppd
endef

$(eval $(call BuildPackage,myprinter-driver))
```

注意：

- C/C++ 必须使用 `$(TARGET_CC)` / `$(TARGET_CXX)`，不能用宿主机 gcc 编译最终路由器二进制。
- 把每个动态库依赖写进包的 `DEPENDS`，并检查目标 SDK 是否有对应包。
- 不要把主机路径、临时目录或宿主机二进制打进 APK。
- 对闭源驱动，先确认再分发的许可权利。

## 4. 编写或修改 PPD

PPD 描述打印机能力、选项和过滤链。关键是过滤器声明必须与实际程序输入/输出格式匹配，不能只改 `NickName`、`ModelName` 或产品名称。

常见过滤器声明形式：

```text
*cupsFilter: "application/vnd.cups-pdf 0 my-filter"
*cupsFilter: "application/vnd.cups-postscript 0 my-filter"
```

上面只是格式示意。实际 PPD 应依据输入 MIME 类型、页面描述语言和过滤器接口编写。过滤器应遵守 CUPS filter 参数约定，从标准输入读取作业数据、向标准输出输出打印数据，并把诊断信息写到标准错误。不要把日志写进标准输出，否则会污染打印数据流。

PPD 的选项（纸张、分辨率、单双面、纸盒、颜色等）必须与打印机真实能力一致。若设备支持 IPP Everywhere，优先评估无驱动打印，而不是维护旧式 PPD。

## 5. 过滤器的实现要点

一个可靠过滤器至少应：

1. 校验参数数量和输入格式。
2. 对临时文件使用安全创建方式，并在退出时清理。
3. 检查子进程退出码、读写错误和磁盘空间。
4. 不把调试文本写入 stdout。
5. 处理空文件、截断数据、超大作业和无效头部。
6. 不静默地把一种打印语言伪装成另一种语言。
7. 在不支持的输入上明确失败，并给出可定位的 stderr 日志。

如果使用 Ghostscript，先在目标机上运行 `gs -h` 确认设备存在，再用真实 PDF 生成输出并检查文件头/数据流。Ghostscript 的设备列表会随编译配置变化，不能只凭构建成功推断某个设备已启用。

## 6. 构建和检查 APK

使用与目标固件完全匹配的 OpenWrt SDK（同版本、target、subtarget、架构和 ABI）：

```sh
./scripts/feeds update -a
./scripts/feeds install -a
make defconfig
make package/myprinter-driver/compile V=s -j2
```

构建后检查：

```sh
find bin/packages -type f -name '*myprinter*.apk' -print
file path/to/myprinter-driver.apk
```

还应检查 APK 的依赖和文件清单。OpenWrt 25.12 使用 APK 包管理；旧版 OpenWrt 的 IPK 不可直接混装。

## 7. 自动化测试建议

把以下检查加入 GitHub Actions：

- 主机端单元测试：过滤器输入、输出、边界条件、错误码。
- 目标架构检查：使用交叉编译器确认 ELF 架构和 ABI。
- 包检查：APK 存在、依赖完整、PPD/filter 安装路径正确。
- Ghostscript 检查：目标机/仿真环境运行 `gs -h`，确认所需设备已启用。
- 数据流测试：固定 PDF 样本经过完整过滤链，检查输出格式和关键头部。
- 真实硬件测试：USB 识别、队列创建、单页/多页出纸、错误恢复。

主机端测试只能验证可自动化的逻辑，不等于真实打印机验收。

## 8. 在路由器上验证

安装后按顺序检查：

```sh
apk info -e cups
lpinfo -v
lpinfo -m
lpstat -t
logread | grep -i cups
```

确认 USB URI、PPD/model 和 filter 都存在后再创建队列。提交测试作业后检查 CUPS error_log。具体命令参数取决于本项目安装的 CUPS 配置和驱动接口。

网络共享时，确认 TCP 631 仅对可信 LAN 开放；如使用 Avahi，检查服务记录、mDNS 广播接口和客户端是否处于同一广播域。Android/Mopria 兼容性必须实际验证。

## 9. 修改本仓库 HP1010 驱动

HP1010 专用逻辑位于：

- `package/hp1010/files/HP-LaserJet_1010-PXL1010.ppd`
- `package/hp1010/files/hp1010-filter`
- `package/hp1010/src/pxl1010-inject.c`
- `package/hp1010/Makefile`

修改原则：

- PPD 只描述 HP1010 已确认的能力和过滤链。
- shell filter 负责调用 Ghostscript 并串接过滤器；确保管道失败时返回失败状态。
- C 注入器只处理预期的 PCL-XL 输入，不能对其他打印机的数据流盲目插入字节。
- 如果改变会话序列，必须提供来源依据和独立测试样本。
- 新型号应建立独立 package/PPD/filter，除非已证明数据流完全兼容。

HP LaserJet 1010、1012、1018、1020 并非可以互换的型号。不要因为名称接近就复用驱动。

## 10. 提交适配请求时请提供

- 打印机完整型号及硬件版本；
- USB VID/PID 或网络接口信息；
- 打印机手册中支持的语言/协议；
- 已知可工作的 Linux/Windows 驱动名称及许可证；
- 脱敏后的样本数据流（不得包含私人文档内容）；
- 目标 OpenWrt 版本和架构；
- 构建日志、CUPS error_log 和真实打印结果。

## 安全提醒

不要为了装驱动而格式化路由器存储、重建 extroot、写入 SPI NOR/MTD 或刷入不匹配架构的固件。打印服务也不要直接暴露到公网。
