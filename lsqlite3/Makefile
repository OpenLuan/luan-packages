include $(TOPDIR)/rules.mk

PKG_NAME:=lsqlite3
# Same 0.9.5 source as the official packages feed (lua.sqlite.org fossil zip),
# but compiled against Lua 5.3 for the luan stack.
PKG_VERSION:=0.9.5
PKG_RELEASE:=1
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

PKG_SOURCE:=lsqlite3_fsl09y.zip
PKG_SOURCE_URL:=http://lua.sqlite.org/index.cgi/zip/
PKG_HASH:=d38402aa7640055d260c1246c36e6d6d31b425a25a805431f13695694466b722
PKG_BUILD_DIR:=$(BUILD_DIR)/$(basename $(PKG_SOURCE))

include $(INCLUDE_DIR)/package.mk

define Package/lsqlite3
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Lua binding for SQLite3 (Lua 5.3)
  DEPENDS:=+liblua5.3 +lua5.3 +libsqlite3
endef

define Package/lsqlite3/description
  lsqlite3 - a Lua wrapper around the SQLite3 database engine (0.9.5).
  Compiled for Lua 5.3; installs to /usr/local/lib/lua/5.3/.
endef

# Two-step compile like the official lua-lsqlite3 package: -shared on the link
# line keeps the linker from pulling crt1 (undefined `main').
define Build/Compile
	cd $(PKG_BUILD_DIR) && \
	$(TARGET_CC) $(TARGET_CFLAGS) $(FPIC) \
		-I$(STAGING_DIR)/usr/include/lua5.3 \
		-c lsqlite3.c -o lsqlite3.o && \
	$(TARGET_CC) $(TARGET_LDFLAGS) -shared \
		lsqlite3.o -o lsqlite3.so \
		-lsqlite3
endef

define Package/lsqlite3/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/lsqlite3.so $(1)/usr/local/lib/lua/5.3/
endef

$(eval $(call BuildPackage,lsqlite3))
