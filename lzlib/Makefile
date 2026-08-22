include $(TOPDIR)/rules.mk

PKG_NAME:=lzlib
PKG_VERSION:=0.4.1.53
PKG_RELEASE:=1
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

# luafan fork of lzlib (tag 0.4.1.53-luafan1, >8192 decompress fix).
# Same fork the luafan Docker base image installs via luarocks.
# Built against Lua 5.3 (luan stack requirement).
PKG_SOURCE_VERSION:=74860732c400b067177c5163d45ec85320822b48
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/luafan/lzlib/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_HASH:=ce56e239030485c446bffba2d904ef6e89b78e98c22f521818964e15cf62afaa

include $(INCLUDE_DIR)/package.mk

define Package/lzlib
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Lua binding for zlib (luafan fork, Lua 5.3)
  DEPENDS:=+liblua5.3 +lua5.3 +zlib
endef

define Package/lzlib/description
  lzlib - Lua binding to the zlib compression library.
  luafan fork with >8192 decompress fix (0.4.1.53-luafan1).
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
		-c lzlib.c -o lzlib.o && \
	$(TARGET_CC) $(TARGET_LDFLAGS) -shared \
		lzlib.o -o zlib.so \
		-lz -lm
endef

define Package/lzlib/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/zlib.so $(1)/usr/local/lib/lua/5.3/
endef

$(eval $(call BuildPackage,lzlib))
