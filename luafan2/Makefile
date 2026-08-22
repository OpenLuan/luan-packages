include $(TOPDIR)/rules.mk

PKG_NAME:=luafan2
PKG_VERSION:=2.0.0
PKG_RELEASE:=3
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

PKG_SOURCE_VERSION:=c7a35cead6361748bbe786671cb36684e3525c6e
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/luafan/luafan2/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_HASH:=9cdd592c6fe8c2b2d23a1fc6ea1cd380d9188a0aa0b54a8009e3cb1970134e1f

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

# Upstream provides the standard CMake install target; cmake.mk sets PKG_INSTALL.

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
	$(Build/Patch)
endef

CMAKE_BINARY_SUBDIR:=build

define Package/luafan2
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=LuaFan v2 runtime (Lua 5.3)
  DEPENDS:=+lua5.3 +liblua5.3 +libevent2 +libevent2-core +libevent2-extra \
           +libevent2-openssl +libevent2-pthreads +libopenssl +libsqlite3 \
           +zlib +libcurl
endef

define Package/luafan2/description
  LuaFan v2 standalone runtime for Lua 5.3. Installs the fan executable and
  fan.so module built with OpenSSL, zlib, curl and SQLite support.
endef

CMAKE_OPTIONS += \
  -DFAN_WITH_OPENSSL=ON \
  -DFAN_WITH_ZLIB=ON \
  -DFAN_WITH_CURL=ON \
  -DFAN_WITH_SQLITE3=ON \
  -DFAN_WITH_MARIADB=OFF \
  -DFAN_WITH_WORKER=ON \
  -DLUAFAN2_TESTING=OFF

# Development staging for optional LuaFan ABI consumers such as lua-curlimp.
# The runtime location stays /usr/bin/fan.so; no public libcurl is replaced.
define Build/InstallDev
	$(INSTALL_DIR) $(1)/usr/lib/luafan2 $(1)/usr/include/luafan2/runtime
	$(CP) $(PKG_BUILD_DIR)/build/fan.so $(1)/usr/lib/luafan2/
	$(CP) $(PKG_BUILD_DIR)/src/runtime/loop.h $(1)/usr/include/luafan2/runtime/
	$(CP) $(PKG_BUILD_DIR)/src/runtime/coro.h $(1)/usr/include/luafan2/runtime/
endef

# Use cmake.mk's standard parallel compile and upstream install targets.
# Package/luafan2/install below assembles the final OpenWrt filesystem layout.

define Package/luafan2/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/build/fan $(1)/usr/bin/fan
	# The runtime resolves fan.so next to /usr/bin/fan at startup.
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/build/fan.so $(1)/usr/bin/fan.so
	# Match the upstream release image's Lua module search path.
	$(INSTALL_DIR) $(1)/usr/local/share/lua/5.3
	$(CP) $(PKG_BUILD_DIR)/lua/. $(1)/usr/local/share/lua/5.3/
	# Install the Webase compatibility modules alongside LuaFan's lua/ tree.
	$(INSTALL_DIR) $(1)/usr/local/share/lua/5.3
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/ctxpool.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/json.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/lru.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/mapping.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/mimetypes.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/route.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/service.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/weakify.lua $(1)/usr/local/share/lua/5.3/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/webfile.lua $(1)/usr/local/share/lua/5.3/
	# mimetypes.lua loads this file from WORKDIR.
	$(INSTALL_DIR) $(1)/usr/local/share/luan
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/mime.types $(1)/usr/local/share/luan/
	# Runtime loads config.d from WORKDIR, where Luan is installed.
	$(INSTALL_DIR) $(1)/usr/local/share/luan/config.d
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/webase/config.d/*.lua $(1)/usr/local/share/luan/config.d/
endef

$(eval $(call BuildPackage,luafan2))
