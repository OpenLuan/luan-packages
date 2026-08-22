include $(TOPDIR)/rules.mk

PKG_NAME:=lua-iconv
PKG_VERSION:=7
PKG_RELEASE:=2
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

# lua-iconv by Alexandre Erwin Ittner (LuaDist mirror, version 7)
# Built against Lua 5.3 (luan stack requirement).
PKG_SOURCE_VERSION:=38770fc29ebdace242c2d97ea045f5c9ec37c61e
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/LuaDist/lua-iconv/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_HASH:=1d5518d13e29293b9893a8eefe211e0d54c367818a1cb4c621748e98663337c2

include $(INCLUDE_DIR)/package.mk

define Package/lua-iconv
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Lua iconv charset conversion binding (Lua 5.3)
  DEPENDS:=+liblua5.3 +lua5.3 +libiconv-full
endef

define Package/lua-iconv/description
  iconv.so - Lua binding to POSIX iconv for charset conversion.
  Compiled for Lua 5.3; installs to /usr/local/lib/lua/5.3/.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
	$(Build/Patch)
endef

# Two-step compile (-c then -shared) keeps crt1 out of the link.
# libiconv-full installs under .../usr/lib/libiconv-full/.
define Build/Compile
	cd $(PKG_BUILD_DIR) && \
	$(TARGET_CC) $(TARGET_CFLAGS) $(FPIC) \
			-I$(STAGING_DIR)/usr/lib/libiconv-full/include \
			-I$(STAGING_DIR)/usr/include/lua5.3 \
		-c luaiconv.c -o luaiconv.o && \
	$(TARGET_CC) $(TARGET_LDFLAGS) -shared \
		luaiconv.o -o iconv.so \
		-L$(STAGING_DIR)/usr/lib/libiconv-full/lib -liconv
endef

define Package/lua-iconv/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/iconv.so $(1)/usr/local/lib/lua/5.3/
endef

$(eval $(call BuildPackage,lua-iconv))
