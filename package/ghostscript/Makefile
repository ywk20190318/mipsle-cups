include $(TOPDIR)/rules.mk

PKG_NAME:=ghostscript
PKG_VERSION:=10.08.0
PKG_RELEASE:=1

PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION).tar.xz
PKG_SOURCE_URL:=https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10080
PKG_HASH:=c20492bc8ebb96c87fa2e52a0926e1cda8cde95d66145e018ac713fed5da38cf
PKG_LICENSE:=AGPL-3.0-only
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_PARALLEL:=1

include $(INCLUDE_DIR)/package.mk

define Package/ghostscript
  SECTION:=utils
  CATEGORY:=Utilities
  SUBMENU:=Printing
  TITLE:=Ghostscript PDF/PostScript interpreter (PXL mono device)
  URL:=https://www.ghostscript.com/
  DEPENDS:=+zlib +libpthread
endef

define Package/ghostscript/description
Ghostscript interpreter for PDF and PostScript rendering. The package is
built for the OpenWrt MT7621 MIPSLE target and is required by the HP1010
pxlmono compatibility filter.
endef

CONFIGURE_ARGS += \
	--prefix=/usr \
	--disable-compile-inits \
	--without-x \
	--enable-little-endian

CONFIGURE_VARS += \
	CC="$(TARGET_CC)" \
	CCAUX="$(HOSTCC)" \
	AR="$(TARGET_AR)" \
	RANLIB="$(TARGET_RANLIB)" \
	STRIP="$(TARGET_STRIP)"

TARGET_CFLAGS += -fPIC
TARGET_LDFLAGS += -Wl,--as-needed

define Build/Compile
	$(MAKE) -C $(PKG_BUILD_DIR) $(TARGET_CONFIGURE_OPTS) CCAUX="$(HOSTCC)"
endef

define Package/ghostscript/install
	$(MAKE) -C $(PKG_BUILD_DIR) install DESTDIR=$(1)
endef

$(eval $(call BuildPackage,ghostscript))
