include $(TOPDIR)/rules.mk

PKG_NAME:=hp1010-driver
PKG_VERSION:=1.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/hp1010-driver
  SECTION:=utils
  CATEGORY:=Utilities
  SUBMENU:=Printing
  TITLE:=HP LaserJet 1010 PXL compatibility filter
  DEPENDS:=+cups +ghostscript +avahi-daemon
endef

define Package/hp1010-driver/description
A small CUPS filter for HP LaserJet 1010. It invokes Ghostscript's pxlmono
device and inserts the documented 8-byte PCL-XL session sequence. Ghostscript
must be installed separately and provide the pxlmono device.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)/src
	$(CP) ./src/*.c $(PKG_BUILD_DIR)/src/
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -Wall -Wextra -O2 \
		-o $(PKG_BUILD_DIR)/pxl1010-inject src/pxl1010-inject.c
endef

define Package/hp1010-driver/install
	$(INSTALL_DIR) $(1)/usr/lib/cups/filter $(1)/usr/share/cups/model
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/pxl1010-inject $(1)/usr/lib/cups/filter/pxl1010-inject
	$(INSTALL_BIN) ./files/hp1010-filter $(1)/usr/lib/cups/filter/hp1010-filter
	$(INSTALL_DATA) ./files/HP-LaserJet_1010-PXL1010.ppd $(1)/usr/share/cups/model/HP-LaserJet_1010-PXL1010.ppd
	$(INSTALL_DIR) $(1)/etc/avahi/services $(1)/usr/sbin
	$(INSTALL_DATA) ./files/cups.service $(1)/etc/avahi/services/cups.service
	$(INSTALL_BIN) ./files/install-hp1010.sh $(1)/usr/sbin/install-hp1010.sh
endef

$(eval $(call BuildPackage,hp1010-driver))
