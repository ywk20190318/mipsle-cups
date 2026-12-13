#!/bin/sh
set -eu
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

echo "[1/3] 检查离线安装文件"
for file in \
  cups-2.2.12-r10.apk \
  ghostscript-10.08.0-r1.apk \
  hp1010-driver-1.0-r1.apk \
  luci-app-cups-1.0-r2.apk \
  SHA256SUMS; do
  [ -s "$DIR/$file" ] || { echo "缺少文件：$DIR/$file"; exit 1; }
done

echo "[2/3] 校验离线文件完整性"
(
  cd "$DIR"
  sha256sum -c SHA256SUMS
)

echo "[3/3] 更新软件源并安装"
apk update
apk add --allow-untrusted --no-cache \
  "$DIR/cups-2.2.12-r10.apk" \
  "$DIR/ghostscript-10.08.0-r1.apk" \
  "$DIR/hp1010-driver-1.0-r1.apk" \
  "$DIR/luci-app-cups-1.0-r2.apk"

for pkg in cups ghostscript hp1010-driver luci-app-cups; do
  apk info -e "$pkg" >/dev/null 2>&1 || { echo "未安装成功：$pkg"; exit 1; }
  echo "[已安装] $pkg"
done

if [ -x /etc/init.d/cupsd ]; then
  /etc/init.d/cupsd enable
  /etc/init.d/cupsd restart
else
  echo "警告：未找到 /etc/init.d/cupsd"
fi

echo "安装完成：LuCI -> 服务 -> 打印机管理"
echo "CUPS Web 管理备用地址：http://路由器IP:631"
echo "HP LaserJet 1010 仍需连接实机验证真实出纸。"
