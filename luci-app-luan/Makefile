include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-luan
PKG_VERSION:=1.0
PKG_RELEASE:=5
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-luan
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=Luan multi-tenant site hosting platform
  DEPENDS:=+luan +luci-base
  PKGARCH:=all
endef

define Package/luci-app-luan/description
  LuCI interface for managing Luan multi-tenant site hosting platform.
  Provides service start/stop/restart controls and configuration
  of host, port, work directory, and authentication settings.
endef

define Build/Prepare
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/luci-app-luan/install
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/controller/luan
	$(INSTALL_DATA) ./luasrc/luci/controller/luan/luan.lua $(1)/usr/lib/lua/luci/controller/luan/

	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/model/cbi
	$(INSTALL_DATA) ./luasrc/luci/model/cbi/luan.lua $(1)/usr/lib/lua/luci/model/cbi/

	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/view/luan
	$(INSTALL_DATA) ./luasrc/luci/view/luan/status.htm $(1)/usr/lib/lua/luci/view/luan/
		$(INSTALL_DATA) ./luasrc/luci/view/luan/logs.htm $(1)/usr/lib/lua/luci/view/luan/
		$(INSTALL_DATA) ./luasrc/luci/view/luan/key.htm $(1)/usr/lib/lua/luci/view/luan/
endef

define Package/luci-app-luan/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	/etc/init.d/luan enable
}
endef

define Package/luci-app-luan/prerm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	/etc/init.d/luan disable
}
endef

$(eval $(call BuildPackage,luci-app-luan))
