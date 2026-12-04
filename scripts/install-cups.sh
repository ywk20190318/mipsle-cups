#!/bin/sh
set -eu
VERSION="v1.0.0"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
DIR="$SCRIPT_DIR"
cd "$DIR"
echo "=== CUPS + HP1010 一键安装 ==="
[ "$(id -u)" = 0 ] || { echo "请使用 root 用户"; exit 1; }
[ -r /etc/openwrt_release ] || { echo "不是 OpenWrt 系统"; exit 1; }
. /etc/openwrt_release
echo "系统：${DISTRIB_RELEASE:-unknown} / ${DISTRIB_TARGET:-unknown} / ${DISTRIB_ARCH:-unknown}"
[ "${DISTRIB_RELEASE:-}" = "25.12.5" ] && [ "${DISTRIB_TARGET:-}" = "ramips/mt7621" ] && [ "${DISTRIB_ARCH:-}" = "mipsel_24kc" ] || { echo "版本或架构不匹配，停止安装"; exit 1; }
for cmd in apk sha256sum; do command -v "$cmd" >/dev/null 2>&1 || { echo "缺少命令：$cmd"; exit 1; }; done
FILES="
cups-2.2.12-r1.apk e086a2926ea54765ab8fb1275884c799adcbe66f89c071113dba7e46ef88b15c
ghostscript-10.08.0-r1.apk dbedadb3560a66202990e01cd2ba88e7d9b2fe0389316616a44c8fae86a57ed6
hp1010-driver-1.0-r1.apk 72ed93b3983602dadddad3675884edaaf8dc79d6da290d6a516d253930289adc
luci-app-cups-1.0-r1.apk f84e1dee68465476918c951dfbfa5abd4ad2c58610100b787d7c6faea69ab9ac
"
# 纯本地安装：所有 APK 必须预先放在本脚本同一目录，不执行任何 GitHub 下载
verify_one() {
 file="$1"; expected="$2"
 [ -s "$DIR/$file" ] || { echo "缺少本地安装包：$DIR/$file"; return 1; }
 actual="$(sha256sum "$DIR/$file" | awk '{print $1}')"
 [ "$actual" = "$expected" ] || { echo "SHA256 校验失败：$file"; echo "期望：$expected"; echo "实际：$actual"; return 1; }
 echo "[本地文件校验通过] $file"
}
echo "[1/4] 校验目录中的四个本地 APK"
printf '%s\n' "$FILES" | while read -r file hash; do
 [ -n "${file:-}" ] || continue
 verify_one "$file" "$hash"
done
echo "[2/4] 复核四个 APK SHA256"
printf '%s\n' "$FILES" | while read -r file hash; do
 [ -n "${file:-}" ] || continue
 actual="$(sha256sum "$file" | awk '{print $1}')"
 [ "$actual" = "$hash" ] || { echo "SHA256 不匹配：$file"; exit 1; }
 echo "[校验通过] $file"
done
echo "[3/4] 更新软件源并安装"
apk update
apk add --allow-untrusted --no-cache "$DIR/cups-2.2.12-r1.apk" "$DIR/ghostscript-10.08.0-r1.apk" "$DIR/hp1010-driver-1.0-r1.apk" "$DIR/luci-app-cups-1.0-r1.apk"
echo "[4/4] 检查安装状态"
for pkg in cups ghostscript hp1010-driver luci-app-cups; do apk info -e "$pkg" >/dev/null 2>&1 || { echo "未安装成功：$pkg"; exit 1; }; echo "[已安装] $pkg"; done
if [ -x /etc/init.d/cupsd ]; then /etc/init.d/cupsd enable; /etc/init.d/cupsd restart; else echo "警告：未找到 /etc/init.d/cupsd"; fi
echo "安装完成：LuCI -> 服务 -> 打印机管理；CUPS：http://路由器IP:631"
echo "安装文件：$DIR"
echo "HP LaserJet 1010 仍需连接实机验证真实出纸。"
