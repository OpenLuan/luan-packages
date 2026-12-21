ARG DOWNLOAD_IMAGE=openwrt-luan-download:24.10-arm64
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
RUN git clone --depth 1 --branch v24.10.8 https://github.com/openwrt/openwrt.git openwrt
WORKDIR /home/docker/openwrt
RUN sed -i 's|https://git.openwrt.org/feed/packages.git|https://github.com/openwrt/packages.git|' feeds.conf.default && \
    ./scripts/feeds update -a && ./scripts/feeds install -a
COPY --chown=docker:docker luan-packages /build/luan-packages
RUN rm -rf package/feeds/packages/lua-openssl package/feeds/packages/lua-lsqlite3 && \
    mkdir -p package/luan && \
    for d in lbase64 lsqlite3 lua-iconv luafan2 lzlib lua-openssl lua-lmd5 luafilesystem53; do cp -a /build/luan-packages/$d package/luan/; done && \
    cp -a /build/luan-packages/luan/Makefile /build/luan-packages/luan/files /build/luan-packages/luan/patches package/luan/ && \
    cp -a /build/luan-packages/luci-app-luan package/luci-app-luan
RUN printf '%s\n' \
    'CONFIG_TARGET_armsr=y' 'CONFIG_TARGET_armsr_armv8=y' 'CONFIG_TARGET_armsr_armv8_DEVICE_generic=y' \
    'CONFIG_TARGET_ROOTFS_PARTSIZE=1024' \
    'CONFIG_PACKAGE_luafan2=y' 'CONFIG_PACKAGE_luan=y' 'CONFIG_PACKAGE_lua-openssl=y' \
    'CONFIG_PACKAGE_lua-lmd5=y' 'CONFIG_PACKAGE_lbase64=y' 'CONFIG_PACKAGE_lzlib=y' \
    'CONFIG_PACKAGE_lsqlite3=y' 'CONFIG_PACKAGE_lua-iconv=y' 'CONFIG_PACKAGE_luafilesystem53=y' \
    'CONFIG_PACKAGE_luci=y' 'CONFIG_PACKAGE_luci-compat=y' 'CONFIG_PACKAGE_luci-ssl=y' \
    'CONFIG_PACKAGE_luci-app-luan=y' '# CONFIG_PACKAGE_lua-gcm is not set' > .config && make defconfig
RUN set -eu; grep -qx 'CONFIG_TARGET_armsr_armv8_DEVICE_generic=y' .config; \
    for p in luan luafan2 lua-openssl lua-lmd5 lbase64 lzlib lsqlite3 lua-iconv luafilesystem53 luci-app-luan; do grep -qx "CONFIG_PACKAGE_${p}=y" .config; done; \
    make download -j$(nproc) V=s; \
    make -j$(nproc) V=s package/firmware/linux-firmware/download package/kernel/gpio-button-hotplug/download \
        package/libs/libmd/download package/libs/libpcap/download package/libs/libselinux/download \
        package/libs/libsepol/download package/libs/musl-fts/download package/libs/ncurses/download \
        package/libs/pcre2/download package/network/utils/linux-atm/download package/network/utils/resolveip/download; \
    for d in package/boot/grub2 package/feeds/luci/csstidy package/feeds/luci/luci-base \
        package/libs/libjson-c package/libs/libubox package/libs/ncurses package/system/fwtool \
        package/system/ucert package/system/usign package/utils/lua; do \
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
    cp -a bin/targets/armsr/armv8/. /out/targets/ && \
    find /out/targets -maxdepth 1 -type f -name '*sdk*.tar.*' -exec mv -t /out/sdk/ {} +
