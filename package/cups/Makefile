include $(TOPDIR)/rules.mk

PKG_NAME:=cups
PKG_VERSION:=2.2.12
PKG_RELEASE:=10

PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-source.tar.gz
PKG_SOURCE_URL:=https://github.com/apple/cups/releases/download/v$(PKG_VERSION)/
PKG_HASH:=0f61ab449e4748a24c6ab355b481ff7691247a140d327b2b7526fce34b7f9aa8
PKG_LICENSE:=GPL-2.0
PKG_LICENSE_FILES:=LICENSE.txt
PKG_BUILD_PARALLEL:=1

include $(INCLUDE_DIR)/package.mk

define Package/cups
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Printing
  TITLE:=Common UNIX Printing System (CUPS) server
  URL:=https://www.cups.org/
  DEPENDS:=+zlib +libpthread +libpng +libjpeg +libusb-1.0 +libstdcpp
endef

define Package/cups/description
CUPS print scheduler, IPP server, USB backend, command line tools and core filters.
This package is built for the OpenWrt MT7621 MIPSLE target.
endef

CONFIGURE_ARGS += \
	--libdir=/usr/lib \
	--with-cups-user=nobody \
	--with-cups-group=nogroup \
	--with-pdftops=none \
	--without-perl \
	--without-python \
	--without-php \
	--enable-shared \
	--enable-image \
	--enable-libusb \
	--disable-acl \
	--disable-dbus \
	--disable-dnssd \
	--disable-ldap \
	--disable-pam \
	--disable-slp \
	--disable-launchd \
	--disable-gssapi \
	--disable-ssl \
	--disable-tiff

TARGET_CFLAGS += -D_GNU_SOURCE
TARGET_LDFLAGS += -Wl,--as-needed

define Build/Compile
	$(MAKE) -C $(PKG_BUILD_DIR) $(TARGET_CONFIGURE_OPTS)
endef

define Package/cups/install
	$(INSTALL_DIR) $(1)/usr $(1)/etc/cups $(1)/etc/init.d
	$(MAKE) -C $(PKG_BUILD_DIR) install DSTROOT=$(1)
	$(MAKE) -C $(PKG_BUILD_DIR)/cups $(TARGET_CONFIGURE_OPTS) DSTROOT="$(1)" STRIP="/bin/true" libcups.so.2 install-libs
	$(MAKE) -C $(PKG_BUILD_DIR)/filter $(TARGET_CONFIGURE_OPTS) DSTROOT="$(1)" STRIP="/bin/true" libcupsimage.so.2 install-libs
	$(INSTALL_CONF) ./files/cupsd.conf $(1)/etc/cups/cupsd.conf
	$(INSTALL_CONF) ./files/cups-files.conf $(1)/etc/cups/cups-files.conf
	$(INSTALL_BIN) ./files/cupsd.init $(1)/etc/init.d/cupsd
	$(INSTALL_DIR) $(1)/var/spool/cups $(1)/var/cache/cups $(1)/var/run/cups $(1)/var/log/cups
	$(INSTALL_DIR) $(1)/usr/share/cups/model
endef

$(eval $(call BuildPackage,cups))
