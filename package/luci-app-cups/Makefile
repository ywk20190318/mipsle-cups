include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-cups
PKG_VERSION:=1.0
PKG_RELEASE:=2

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-cups
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=LuCI web interface for CUPS printer management
  DEPENDS:=+luci-base +luci-lua-runtime +cups +hp1010-driver
endef

define Package/luci-app-cups/description
Native LuCI interface for CUPS: USB printer discovery, queue management,
printer enable/disable, job monitoring/cancellation, service controls and logs.
endef

define Build/Compile
endef

define Package/luci-app-cups/install
	$(INSTALL_DIR) $(1)/usr/share/luci/menu.d
	$(INSTALL_DATA) ./files/luci-app-cups.json $(1)/usr/share/luci/menu.d/luci-app-cups.json
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/controller
	$(INSTALL_DATA) ./files/controller/cups.lua $(1)/usr/lib/lua/luci/controller/cups.lua
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/view/cups
	$(INSTALL_DATA) ./files/view/cups/index.htm $(1)/usr/lib/lua/luci/view/cups/index.htm
endef

$(eval $(call BuildPackage,luci-app-cups))
