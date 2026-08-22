include $(TOPDIR)/rules.mk

PKG_NAME:=luafilesystem53
PKG_VERSION:=1.8.0
PKG_RELEASE:=1
PKG_SOURCE_VERSION:=7c6e1b013caec0602ca4796df3b1d7253a2dd258
PKG_SOURCE:=luafilesystem-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/keplerproject/luafilesystem/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_SOURCE_SUBDIR:=luafilesystem-$(PKG_SOURCE_VERSION)
PKG_HASH:=5bddb6971adbc0c48daf913b38ce40168c808c3c33b639ea9a9ddd30a60c85bd
PKG_BUILD_DIR:=$(BUILD_DIR)/luafilesystem53-$(PKG_VERSION)

include $(INCLUDE_DIR)/package.mk

define Package/luafilesystem53
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=LuaFileSystem for Lua 5.3 (isolated ABI)
  DEPENDS:=+lua5.3 +liblua5.3
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
endef

define Build/Configure
endef

define Build/Compile
	$(TARGET_CC) -I$(STAGING_DIR)/usr/include/lua5.3 \
		$(TARGET_CFLAGS) $(FPIC) $(TARGET_CPPFLAGS) -shared \
		-o $(PKG_BUILD_DIR)/lfs.so $(PKG_BUILD_DIR)/src/lfs.c \
		$(TARGET_LDFLAGS) -llua5.3
endef

define Package/luafilesystem53/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/lfs.so $(1)/usr/local/lib/lua/5.3/lfs.so
endef

$(eval $(call BuildPackage,luafilesystem53))
