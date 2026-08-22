include $(TOPDIR)/rules.mk

PKG_NAME:=lbase64
PKG_VERSION:=1.0
PKG_RELEASE:=2
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

# LuaDist/lbase64 master (no tags; dist.info says 5.1 target).
# Same source luarocks installs as lbase64.
# Built against Lua 5.3 (luan stack requirement).
PKG_SOURCE_VERSION:=23143f34b0dd293cd815dce2f616de2545c33d58
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/LuaDist/lbase64/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_HASH:=94938451e143d106237fe05f7c926228cb873bf02706a8c1529e331acc725d42

include $(INCLUDE_DIR)/package.mk

define Package/lbase64
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Lua base64 encoding/decoding (Lua 5.3)
  DEPENDS:=+liblua5.3 +lua5.3
endef

define Package/lbase64/description
  base64.so - Lua base64 encode/decode (lbase64).
  Compiled for Lua 5.3; installs to /usr/local/lib/lua/5.3/.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
	$(Build/Patch)
endef

# Two-step compile (-c then -shared) keeps crt1 out of the link.
define Build/Compile
	cd $(PKG_BUILD_DIR) && \
	$(TARGET_CC) $(TARGET_CFLAGS) $(FPIC) \
		-I$(STAGING_DIR)/usr/include/lua5.3 \
		-c lbase64.c -o lbase64.o && \
	$(TARGET_CC) $(TARGET_LDFLAGS) -shared \
		lbase64.o -o base64.so
endef

define Package/lbase64/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/base64.so $(1)/usr/local/lib/lua/5.3/
endef

$(eval $(call BuildPackage,lbase64))
