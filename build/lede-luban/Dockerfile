ARG DOWNLOAD_IMAGE=lede-luan-download:luban
FROM ubuntu:22.04 AS download
ENV DEBIAN_FRONTEND=noninteractive TZ=UTC
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential clang flex bison gawk gettext git libncurses5-dev libssl-dev \
    python3 python3-distutils python3-setuptools rsync unzip zlib1g-dev file wget curl ca-certificates \
    subversion swig time xsltproc libelf-dev cpio rename quilt bc patch bzip2 xz-utils \
    autoconf automake libtool texinfo gperf device-tree-compiler && rm -rf /var/lib/apt/lists/*
RUN useradd -m -s /bin/bash docker
USER docker
WORKDIR /home/docker
RUN git init openwrt && cd openwrt && git remote add origin https://github.com/coolsnowwolf/lede.git && \
    git fetch --depth 1 origin f9dcc54b24e3f7fc7e8cd6db05f9e545eff67486 && git checkout --detach FETCH_HEAD
WORKDIR /home/docker/openwrt
RUN sed -i 's|https://git.openwrt.org/feed/packages.git|https://github.com/openwrt/packages.git|' feeds.conf.default && \
    sed -i -e '/mirrors\.aliyun\.com/d' -e '/mirrors\.tencent\.com/d' \
        -e '/mirror\.nju\.edu\.cn/d' -e '/mirrors\.hust\.edu\.cn/d' -e '/mirrors\.ustc\.edu\.cn/d' \
        scripts/download.pl && \
    ./scripts/feeds update -a && ./scripts/feeds install -a
# jdcloud_re-cp-02 (JDCloud RE-CP-02, a.k.a. LuBan) ships natively in this lede
# baseline with the same 16MB flash partition layout as the historical custom
# jdcloud_luban device, so no device patch is needed here. Its Wi-Fi 6 chip
# (MT7915) is covered by the device's own DEVICE_PACKAGES
# (kmod-mt7915-firmware), but kmod-mt7915e depends on @DRIVER_11AX_SUPPORT —
# a hidden bool in hostapd's Config.in that nothing selects, so defconfig
# silently dropped the package. Give it a prompt so the config seed below
# can enable it explicitly.
RUN sed -i '/^config DRIVER_11AX_SUPPORT$/,/^$/s/^\tbool$/\tbool "MediaTek 802.11ax (Wi-Fi 6) support"/' \
        package/network/services/hostapd/Config.in && \
    grep -q 'bool "MediaTek 802.11ax (Wi-Fi 6) support"' package/network/services/hostapd/Config.in
COPY --chown=docker:docker luan-packages /build/luan-packages
RUN rm -rf package/feeds/packages/lua-openssl package/feeds/packages/lua-lsqlite3 \
        package/feeds/telephony/baresip package/feeds/luci/luci-app-samba \
        package/feeds/luci/luci-app-samba4 package/feeds/luci/luci-app-passwall \
        package/feeds/luci/luci-app-passwall2 package/feeds/packages/luci-app-iptv \
        package/feeds/packages/luci-app-pon package/feeds/packages/luci-app-pon-setup && \
    mkdir -p package/luan && \
    for d in libcurl-impersonate lbase64 lsqlite3 lua-iconv luafan2 lzlib lua-openssl lua-lmd5 luafilesystem53; do cp -a /build/luan-packages/$d package/luan/; done && \
    cp -a /build/luan-packages/luan/Makefile /build/luan-packages/luan/files /build/luan-packages/luan/patches package/luan/ && \
    cp -a /build/luan-packages/luci-app-luan package/luci-app-luan
# Size-budget config for the 16MB flash (firmware partition 0xf70000 = 15808K):
# - squashfs block size 1024k: measured on a real untrimmed rootfs tree,
#   larger blocks compress better with xz (64k: 14,905,206B / 256k:
#   14,002,189B / 512k: 13,668,074B / 1024k: 13,454,478B), so the historical
#   64k guess was counter-productive.
# - drop coremark and use ip-tiny instead of ip-full (historical luban device
#   trimmed the same class of extras)
# - CONFIG_DRIVER_11AX_SUPPORT=y enables the now-promptable Wi-Fi 6 gate so
#   the device's kmod-mt7915-firmware/kmod-mt7915e resolve (see patch above)
RUN printf '%s\n' \
    'CONFIG_TARGET_ramips=y' 'CONFIG_TARGET_ramips_mt7621=y' \
    'CONFIG_TARGET_ramips_mt7621_DEVICE_jdcloud_re-cp-02=y' \
    'CONFIG_TARGET_SQUASHFS_BLOCK_SIZE=1024' \
    'CONFIG_DRIVER_11AX_SUPPORT=y' \
    'CONFIG_PACKAGE_luafan2=y' 'CONFIG_PACKAGE_luan=y' 'CONFIG_PACKAGE_libcurl-impersonate=y' \
    'CONFIG_PACKAGE_lua-curlimp=y' 'CONFIG_PACKAGE_libstdcpp=y' 'CONFIG_PACKAGE_lua-openssl=y' \
    'CONFIG_PACKAGE_lua-lmd5=y' 'CONFIG_PACKAGE_lbase64=y' 'CONFIG_PACKAGE_lzlib=y' \
    'CONFIG_PACKAGE_lsqlite3=y' 'CONFIG_PACKAGE_lua-iconv=y' 'CONFIG_PACKAGE_luafilesystem53=y' \
    'CONFIG_PACKAGE_luci=y' 'CONFIG_PACKAGE_luci-compat=y' 'CONFIG_PACKAGE_luci-ssl-openssl=y' \
    '# CONFIG_PACKAGE_luci-ssl is not set' '# CONFIG_PACKAGE_libustream-mbedtls is not set' \
    'CONFIG_PACKAGE_libustream-openssl=y' \
    'CONFIG_PACKAGE_luci-app-luan=y' '# CONFIG_PACKAGE_lua-gcm is not set' \
    '# CONFIG_PACKAGE_coremark is not set' \
    'CONFIG_PACKAGE_ip-tiny=y' '# CONFIG_PACKAGE_ip-full is not set' > .config && \
    make defconfig > /tmp/luan-defconfig.log 2>&1 && cat /tmp/luan-defconfig.log && \
    ! grep -q 'recursive dependency detected' /tmp/luan-defconfig.log
RUN set -eu; grep -qx 'CONFIG_TARGET_ramips_mt7621_DEVICE_jdcloud_re-cp-02=y' .config; \
    grep -qx 'CONFIG_TARGET_SQUASHFS_BLOCK_SIZE=1024' .config; \
    grep -qx 'CONFIG_DRIVER_11AX_SUPPORT=y' .config; \
    grep -qx 'CONFIG_PACKAGE_kmod-mt7915-firmware=y' .config; \
    grep -qx 'CONFIG_PACKAGE_kmod-mt7915e=y' .config; \
    for p in luan luafan2 libcurl-impersonate lua-curlimp libstdcpp lua-openssl lua-lmd5 lbase64 lzlib lsqlite3 lua-iconv luafilesystem53 luci-app-luan; do grep -qx "CONFIG_PACKAGE_${p}=y" .config; done; \
    grep -qx 'CONFIG_PACKAGE_luci-ssl-openssl=y' .config; \
    grep -qx 'CONFIG_PACKAGE_libustream-openssl=y' .config; \
    ! grep -Eq '^CONFIG_PACKAGE_(luci-ssl|libustream-mbedtls|libustream-wolfssl)=[ym]$' .config; \
    make download -j$(nproc) V=s; \
    make package/network/services/hostapd/download -j$(nproc) V=s; \
    # libbpf: the iproute2 package dir (selected by CONFIG_PACKAGE_ip-tiny)
    # lists libs/libbpf/compile as an unconditional prereq, but libbpf itself
    # stays unselected (unlike jd01, whose ip-full pulls it in), so plain
    # `make download` skips it and the offline world build then fails fetching
    # it via git. Fetch it explicitly; the git-clone fallback tarball matches
    # PKG_MIRROR_HASH (verified ef379723...).
    make package/libs/libbpf/download V=s; \
    make package/luan/libcurl-impersonate/download -j$(nproc) V=s; \
    make tools/lz4/download V=s; \
    make -j$(nproc) V=s package/feeds/packages/acl/download package/feeds/packages/attr/download \
        package/feeds/packages/bind/download package/feeds/packages/coreutils/download \
        package/feeds/packages/giflib/download package/feeds/packages/liburcu/download \
        package/feeds/packages/libuv/download package/feeds/packages/pcre2/download \
        package/firmware/cypress-firmware/download package/firmware/linux-firmware/download \
        package/libs/argp-standalone/download package/libs/gmp/download package/libs/libcap/download \
        package/libs/libmd/download package/libs/libpcap/download package/libs/libselinux/download \
        package/libs/libsepol/download package/libs/musl-fts/download package/libs/ncurses/download \
        package/network/utils/linux-atm/download package/network/utils/resolveip/download package/utils/bzip2/download; \
    for d in package/feeds/luci/csstidy package/feeds/luci/luci-base package/libs/libjson-c \
        package/libs/libubox package/libs/ncurses package/system/fwtool package/system/ucert \
        package/system/usign package/utils/lua; do \
        make -C "$d" TOPDIR="$PWD" HOST_BUILD=1 download V=s; \
    done; \
    echo LUAN_DOWNLOAD_DONE
FROM ${DOWNLOAD_IMAGE} AS compile
USER docker
WORKDIR /home/docker/openwrt
RUN make -j$(nproc) V=s && echo LUAN_COMPILE_DONE
# The device IMAGE_SIZE (16000k) exceeds the real firmware partition
# (0xf70000 = 15808K), so enforce the partition limit explicitly.
RUN set -eu; \
    f=$(ls bin/targets/ramips/mt7621/openwrt-ramips-mt7621-jdcloud_re-cp-02-squashfs-sysupgrade.bin); \
    sz=$(stat -c%s "$f"); \
    echo "sysupgrade size: $sz bytes (partition limit 16187392)"; \
    [ "$sz" -le 16187392 ]
RUN make CONFIG_SDK=y target/compile && echo LUAN_SDK_DONE
USER root
RUN mkdir -p /out/packages /out/targets /out/sdk && \
    cp -a bin/packages/. /out/packages/ && \
    cp -a bin/targets/ramips/mt7621/. /out/targets/ && \
    find /out/targets -maxdepth 1 -type f -name '*sdk*.tar.*' -exec mv -t /out/sdk/ {} +