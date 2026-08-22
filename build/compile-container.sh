#!/bin/bash
set -euo pipefail
if [ "$(id -u)" = 0 ]; then
    mkdir -p /out
    chown docker:docker /out
    exec runuser -u docker -- bash "$0" "$@"
fi
cd /home/docker/openwrt
mkdir -p /out/packages /out/targets
make -j6 V=s 2>&1 | tee /out/build.log
cp -a bin/packages/. /out/packages/
cp -a "bin/targets/$1/$2/." /out/targets/
cd /out
find packages targets -type f -print0 | sort -z | xargs -0 sha256sum > checksums.sha256
sha256sum -c checksums.sha256 > checksum-validation.log
printf '%s\n' CLEAN_COMPILE_EXPORT_DONE | tee -a build.log
