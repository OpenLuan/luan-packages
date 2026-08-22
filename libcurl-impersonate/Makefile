include $(TOPDIR)/rules.mk

PKG_NAME:=libcurl-impersonate
PKG_VERSION:=2.2.3
PKG_RELEASE:=1
PKG_SOURCE:=curl-impersonate-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/lexiforest/curl-impersonate/tar.gz/refs/tags/
PKG_SOURCE_URL_FILE:=v$(PKG_VERSION)
PKG_HASH:=62a4a935e791276194974aa106fbaa0610a49353cb5f361b2c6277fcb8270b17
PKG_BUILD_DIR:=$(BUILD_DIR)/curl-impersonate-$(PKG_VERSION)
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_PARALLEL:=1
# BoringSSL ships pregenerated sources; Go is optional with tests/FIPS off.

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

# ExternalProject must not fetch anything during compile. Every archive is a
# standard OpenWrt download with a pinned hash; CMake receives file:// URLs.
define ci-download
define Download/$(1)
  FILE:=$(1)
  URL:=$(2)
  URL_FILE:=$(3)
  HASH:=$(4)
endef
$$(eval $$(call Download,$(1)))
endef
$(eval $(call ci-download,zlib-1.3.1.tar.gz,https://github.com/madler/zlib/releases/download/v1.3.1/,zlib-1.3.1.tar.gz,9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23))
$(eval $(call ci-download,zstd-1.5.7.tar.gz,https://github.com/facebook/zstd/releases/download/v1.5.7/,zstd-1.5.7.tar.gz,eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3))
$(eval $(call ci-download,brotli-1.2.0.tar.gz,https://codeload.github.com/google/brotli/tar.gz/refs/tags/,v1.2.0,816c96e8e8f193b40151dad7e8ff37b1221d019dbcb9c35cd3fadbfe6477dfec))
$(eval $(call ci-download,156c7b75ae9b8c3b3f847acf264f17594c3859fb.zip,https://github.com/google/boringssl/archive/,156c7b75ae9b8c3b3f847acf264f17594c3859fb.zip,450e169b284697c6eafe523cb7679f4221fbe1a0993f773a566c33b188762844))
$(eval $(call ci-download,nghttp2-1.63.0.tar.bz2,https://github.com/nghttp2/nghttp2/releases/download/v1.63.0/,nghttp2-1.63.0.tar.bz2,607b174554d22a828bc532d1d734fe0f729b5d5ed207f2f12e96a62e83f29c55))
$(eval $(call ci-download,ngtcp2-1.20.0.tar.bz2,https://github.com/ngtcp2/ngtcp2/releases/download/v1.20.0/,ngtcp2-1.20.0.tar.bz2,871ec97ad86803cf312901b0c393b0ee70163e25a87c9b2894d1234341ce4e97))
$(eval $(call ci-download,nghttp3-1.15.0.tar.bz2,https://github.com/ngtcp2/nghttp3/releases/download/v1.15.0/,nghttp3-1.15.0.tar.bz2,c6c491a52804814098e446630e6efc459afc0d3da7952ffe6cbdc0b3f99b2b62))
$(eval $(call ci-download,c-ares-1.34.8.tar.gz,https://github.com/c-ares/c-ares/releases/download/v1.34.8/,c-ares-1.34.8.tar.gz,c222b6d681096f9444d2c4863d2c1174019e27cacca0a4a5c114d36dd7d7bf78))
$(eval $(call ci-download,curl-8_22_0.tar.gz,https://codeload.github.com/curl/curl/tar.gz/,curl-8_22_0,222c6b5c1f368ac63aed59bce2774eb5def9e8e67e46e800be182e684d2845a3))

define Package/libcurl-impersonate
  SECTION:=libs
  CATEGORY:=Libraries
  TITLE:=Browser TLS/HTTP fingerprint library (experimental)
  URL:=https://github.com/lexiforest/curl-impersonate
  DEPENDS:=+libstdcpp +libpthread +ca-bundle
endef

define Package/libcurl-impersonate/description
  Optional source-built browser fingerprint library with private static
  dependencies. Does not replace system libcurl or OpenSSL. Platform and
  same-process coexistence validation is required before production use.
endef

CMAKE_BINARY_SUBDIR:=build
CMAKE_OPTIONS += -DCI_DL_DIR=$(DL_DIR) -DCMAKE_SYSROOT=$(TOOLCHAIN_DIR) \
  -DCURL_IMPERSONATE_VERSION=$(PKG_VERSION) -DUSE_LIBIDN2=OFF \
  -DCURL_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt \
  -DCURL_CA_PATH=/etc/ssl/certs -DSUBJOBS=$(if $(CONFIG_PKG_BUILD_JOBS),$(CONFIG_PKG_BUILD_JOBS),2) \
  -DCMAKE_CXX_FLAGS=-Wno-error=stringop-overflow

# BoringSSL assembly is not assumed to support every OpenWrt CPU.
ifneq ($(CONFIG_ARCH),"x86_64")
ifneq ($(CONFIG_ARCH),"aarch64")
CMAKE_OPTIONS += -DDISABLE_BORINGSSL_ASM=ON
endif
endif

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	tar -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --strip-components=1
	$(Build/Patch)
	$(CP) ./files/openwrt.cmake $(PKG_BUILD_DIR)/openwrt.cmake
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/usr/include/curl-impersonate $(1)/usr/lib/curl-impersonate
	$(CP) $(PKG_INSTALL_DIR)/usr/include/curl $(1)/usr/include/curl-impersonate/
	$(CP) $(PKG_INSTALL_DIR)/usr/lib/libcurl-impersonate.so* $(1)/usr/lib/curl-impersonate/
endef

define Package/libcurl-impersonate/install
	$(INSTALL_DIR) $(1)/usr/lib
	$(CP) $(PKG_INSTALL_DIR)/usr/lib/libcurl-impersonate.so* $(1)/usr/lib/
endef

$(eval $(call BuildPackage,libcurl-impersonate))
