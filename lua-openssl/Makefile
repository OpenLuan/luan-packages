include $(TOPDIR)/rules.mk

PKG_NAME:=lua-openssl
PKG_VERSION:=1.0
PKG_RELEASE:=2
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

PKG_SOURCE_VERSION:=9eab06a
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/zhaozg/lua-openssl/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_HASH:=dc6e46fb24485ec0b0825c99423e4710cbbf26a400b9ce0003287073c47a7132

include $(INCLUDE_DIR)/package.mk

define Package/lua-openssl
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  DEPENDS:=+liblua5.3 +lua5.3 +libopenssl
  TITLE:=LUA-OPENSSL (Lua 5.3)
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
	$(Build/Patch)
	$(CP) ./openwrt $(PKG_BUILD_DIR)
endef

TARGET_CPPFLAGS += -I$(STAGING_DIR)/usr/include/lua5.3
MAKE_PATH = openwrt

define Package/lua-openssl/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/*.so $(1)/usr/local/lib/lua/5.3/
endef

$(eval $(call BuildPackage,lua-openssl))
