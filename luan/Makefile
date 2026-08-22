include $(TOPDIR)/rules.mk

PKG_NAME:=luan
PKG_VERSION:=1.0
PKG_RELEASE:=13
PKG_MAINTAINER:=Sam Chang <sam.chang@me.com>

# Public OpenLuan source pinned to an immutable commit and codeload archive.
PKG_SOURCE_VERSION:=39d9a05530c16e591390ee7f4847c2fa9590e6c8
PKG_SOURCE:=luan-$(PKG_SOURCE_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/OpenLuan/luan/tar.gz/
PKG_SOURCE_URL_FILE:=$(PKG_SOURCE_VERSION)
PKG_SOURCE_SUBDIR:=luan-$(PKG_SOURCE_VERSION)
PKG_HASH:=c62f8f015c1f6502a5e9046eb9f51df43cbd4c96449e21a708f28a88a16cafeb
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_SOURCE_SUBDIR)

include $(INCLUDE_DIR)/package.mk

define Package/luan
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Luan multi-tenant site hosting platform (LuaFan v2, Lua 5.3)
  DEPENDS:=+luafan2 +lua5.3 +liblua5.3 +lzlib +lua-openssl +lua-lmd5 +luafilesystem53 \
           +libopenssl +zlib +libsqlite3 +libcurl +libevent2-pthreads
endef

define Package/luan/description
  Luan - lightweight multi-tenant site hosting platform with AI-powered
  code assistants, running on the LuaFan v2 runtime and embedded Webase.

  Optional runtime components omitted from the OpenWrt package:
  - MariaDB / Redis: not supported or included; SQLite is the only database backend
  - curlimp: optional browser TLS fingerprinting native module
  - git: needed only for Git MCP and Git-based site cloning
  - nginx: optional reverse proxy / TLS termination; Luan serves HTTP itself
  - gh CLI: best-effort for mcp_client_gh (works without)
  - lpeg / lua-protobuf: Docker image convenience modules not referenced by
    the current Luan source tree

  LuaFan v2 supplies the fan executable/module, Lua runtime helpers, and
  Webase compatibility modules. Lua 5.3 bindings for lfs, md5, zlib,
  OpenSSL, base64, and iconv are provided by the corresponding packages.
endef


# recursive expansion so $(1) binds at install time
LUAN_ROOT=$(1)/usr/local/share/luan

# OpenWrt handles the pinned public codeload archive, hash verification and patches.
define Build/Prepare
	$(call Build/Prepare/Default)
endef

define Build/Configure
endef

# Build the native scanner, optional curlimp binding and hash web assets.
define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) $(FPIC) -pthread -shared \
	-I$(STAGING_DIR)/usr/include/lua5.3 \
	-o $(PKG_BUILD_DIR)/file_scan.so \
	$(PKG_BUILD_DIR)/native/file_scan.c
	if [ "$(CONFIG_PACKAGE_lua-curlimp)" = "y" ] || [ "$(CONFIG_PACKAGE_lua-curlimp)" = "m" ]; then \
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) $(FPIC) -shared \
			-I$(STAGING_DIR)/usr/include/lua5.3 \
		-I$(STAGING_DIR)/usr/include/curl-impersonate \
		-I$(STAGING_DIR)/usr/include/luafan2 \
		-o $(PKG_BUILD_DIR)/curlimp.so \
		$(PKG_BUILD_DIR)/curl-impersonate/luacurlimp.c \
		$(TARGET_LDFLAGS) \
		-L$(STAGING_DIR)/usr/lib/curl-impersonate -lcurl-impersonate \
		-L$(STAGING_DIR)/usr/lib/luafan2 -l:fan.so \
		-llua5.3 -levent_core -Wl,-z,defs -Wl,-rpath,/usr/bin; \
	fi
	( cd $(PKG_BUILD_DIR) && \
		for dir in web/_admin web/_agent; do \
			if [ -f "$$$$dir/index.html" ]; then \
				for f in "$$$$dir"/*.js "$$$$dir"/*.css; do \
					[ -f "$$$$f" ] || continue; \
					bn=`basename "$$$$f"`; name=`basename "$$$$bn" .js`; ext=js; \
					case "$$$$bn" in *.css) name=`basename "$$$$bn" .css`; ext=css;; esac; \
					hash=`md5sum "$$$$f" | cut -c1-8`; \
					mv "$$$$f" "$$$$dir/$$$$name.$$$$hash.$$$$ext"; \
					sed -i "s|$$$$bn|$$$$name.$$$$hash.$$$$ext|g" "$$$$dir/index.html"; \
				done; \
			fi; \
		done )
endef

define Package/luan/install
	$(INSTALL_DIR) $(LUAN_ROOT)
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/*.lua $(LUAN_ROOT)/
	$(INSTALL_DIR) $(LUAN_ROOT)/providers
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/providers/*.lua $(LUAN_ROOT)/providers/
	$(INSTALL_DIR) $(LUAN_ROOT)/handle
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/handle/*.lua $(LUAN_ROOT)/handle/
	$(INSTALL_DIR) $(LUAN_ROOT)/database
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/database/*.lua $(LUAN_ROOT)/database/
	$(INSTALL_DIR) $(LUAN_ROOT)/im_adapters
	$(CP) $(PKG_BUILD_DIR)/im_adapters/. $(LUAN_ROOT)/im_adapters/
	$(INSTALL_DIR) $(LUAN_ROOT)/service
	for f in $(PKG_BUILD_DIR)/service/*.lua; do \
		[ -f "$$$$f" ] || continue; \
		$(INSTALL_DATA) "$$$$f" $(LUAN_ROOT)/service/; \
	done
	$(INSTALL_DIR) $(LUAN_ROOT)/scripts
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/scripts/hash_assets.sh $(LUAN_ROOT)/scripts/
	$(INSTALL_DIR) $(LUAN_ROOT)/web
	$(CP) $(PKG_BUILD_DIR)/web/. $(LUAN_ROOT)/web/
	if [ -d "$(PKG_BUILD_DIR)/manifest" ]; then \
		$(INSTALL_DIR) $(LUAN_ROOT)/manifest; \
		$(CP) $(PKG_BUILD_DIR)/manifest/. $(LUAN_ROOT)/manifest/; \
	fi
		$(INSTALL_DIR) $(LUAN_ROOT)/unit
		for f in $(PKG_BUILD_DIR)/tests/*.lua; do \
			[ -f "$$$$f" ] || continue; \
			$(INSTALL_DATA) "$$$$f" $(LUAN_ROOT)/unit/; \
		done
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/file_scan.so $(1)/usr/local/lib/lua/5.3/
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/luan.init $(1)/etc/init.d/luan
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./files/luan.config $(1)/etc/config/luan
endef

define Package/lua-curlimp
  SUBMENU:=Lua
  SECTION:=lang
  CATEGORY:=Languages
  TITLE:=Optional LuaFan browser fingerprint binding (Lua 5.3)
  DEPENDS:=+libcurl-impersonate +luafan2 +liblua5.3 +libevent2-core
endef

define Package/lua-curlimp/description
  Optional curlimp binding selected from Luan optional components. Installed
  as a separate IPK; it does not make the base luan package depend on curlimp.
endef

define Package/lua-curlimp/install
	$(INSTALL_DIR) $(1)/usr/local/lib/lua/5.3 $(1)/usr/lib
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/curlimp.so $(1)/usr/local/lib/lua/5.3/
	$(LN) ../bin/fan.so $(1)/usr/lib/fan.so
endef

$(eval $(call BuildPackage,luan))
$(eval $(call BuildPackage,lua-curlimp))
