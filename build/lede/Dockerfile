ARG DOWNLOAD_IMAGE=lede-luan-download:jd01-32m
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
COPY --chown=docker:docker luan-packages /build/luan-packages
RUN git apply /build/luan-packages/build/lede/jd01-32m.patch && \
    rm -rf package/feeds/packages/lua-openssl package/feeds/packages/lua-lsqlite3 \
        package/feeds/telephony/baresip package/feeds/luci/luci-app-samba \
        package/feeds/luci/luci-app-samba4 package/feeds/luci/luci-app-passwall \
        package/feeds/luci/luci-app-passwall2 package/feeds/packages/luci-app-iptv \
        package/feeds/packages/luci-app-pon package/feeds/packages/luci-app-pon-setup && \
    mkdir -p package/luan && \
    for d in libcurl-impersonate lbase64 lsqlite3 lua-iconv luafan2 lzlib lua-openssl lua-lmd5 luafilesystem53; do cp -a /build/luan-packages/$d package/luan/; done && \
    cp -a /build/luan-packages/luan/Makefile /build/luan-packages/luan/files /build/luan-packages/luan/patches package/luan/ && \
    cp -a /build/luan-packages/luci-app-luan package/luci-app-luan
RUN printf '%s\n' \
    'CONFIG_TARGET_ramips=y' 'CONFIG_TARGET_ramips_mt7621=y' \
    'CONFIG_TARGET_ramips_mt7621_DEVICE_jdcloud_re-sp-01b-32m=y' \
    'CONFIG_PACKAGE_luafan2=y' 'CONFIG_PACKAGE_luan=y' 'CONFIG_PACKAGE_libcurl-impersonate=y' \
    'CONFIG_PACKAGE_lua-curlimp=y' 'CONFIG_PACKAGE_libstdcpp=y' 'CONFIG_PACKAGE_lua-openssl=y' \
    'CONFIG_PACKAGE_lua-lmd5=y' 'CONFIG_PACKAGE_lbase64=y' 'CONFIG_PACKAGE_lzlib=y' \
    'CONFIG_PACKAGE_lsqlite3=y' 'CONFIG_PACKAGE_lua-iconv=y' 'CONFIG_PACKAGE_luafilesystem53=y' \
    'CONFIG_PACKAGE_luci=y' 'CONFIG_PACKAGE_luci-compat=y' 'CONFIG_PACKAGE_luci-ssl-openssl=y' \
    '# CONFIG_PACKAGE_luci-ssl is not set' '# CONFIG_PACKAGE_libustream-mbedtls is not set' \
    'CONFIG_PACKAGE_libustream-openssl=y' \
    'CONFIG_PACKAGE_luci-app-luan=y' '# CONFIG_PACKAGE_lua-gcm is not set' > .config && \
    make defconfig > /tmp/luan-defconfig.log 2>&1 && cat /tmp/luan-defconfig.log && \
    ! grep -q 'recursive dependency detected' /tmp/luan-defconfig.log
RUN set -eu; grep -qx 'CONFIG_TARGET_ramips_mt7621_DEVICE_jdcloud_re-sp-01b-32m=y' .config; \
    for p in luan luafan2 libcurl-impersonate lua-curlimp libstdcpp lua-openssl lua-lmd5 lbase64 lzlib lsqlite3 lua-iconv luafilesystem53 luci-app-luan; do grep -qx "CONFIG_PACKAGE_${p}=y" .config; done; \
    grep -qx 'CONFIG_PACKAGE_luci-ssl-openssl=y' .config; \
    grep -qx 'CONFIG_PACKAGE_libustream-openssl=y' .config; \
    ! grep -Eq '^CONFIG_PACKAGE_(luci-ssl|libustream-mbedtls|libustream-wolfssl)=[ym]$' .config; \
    make download -j$(nproc) V=s; \
    make package/network/services/hostapd/download -j$(nproc) V=s; \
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
RUN make CONFIG_SDK=y target/compile && echo LUAN_SDK_DONE
USER root
RUN mkdir -p /out/packages /out/targets /out/sdk && \
    cp -a bin/packages/. /out/packages/ && \
    cp -a bin/targets/ramips/mt7621/. /out/targets/ && \
    find /out/targets -maxdepth 1 -type f -name '*sdk*.tar.*' -exec mv -t /out/sdk/ {} +
