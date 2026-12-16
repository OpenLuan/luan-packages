# From-scratch LEDE / OpenWrt builds

Use `prepare` then `compile` (`download` is a prepare alias). No externally prepared image or prebuilt toolchain is required.

```sh
sh luan-packages/build/lede/build.sh prepare
sh luan-packages/build/lede/build.sh compile
sh luan-packages/build/lede-luban/build.sh prepare
sh luan-packages/build/lede-luban/build.sh compile
sh luan-packages/build/openwrt-arm64/build.sh prepare
sh luan-packages/build/openwrt-arm64/build.sh compile
sh luan-packages/build/openwrt-arm64-23.05/build.sh prepare
sh luan-packages/build/openwrt-arm64-23.05/build.sh compile
```

Prepare starts from Ubuntu22.04, installs host dependencies, fetches sources/feeds, injects the complete target configuration and runs standard downloads including extra target/host compile dependencies. It does not build the toolchain or firmware. Set `BUILD_PROXY` for HTTP/HTTPS proxy build arguments; they are not persisted as image ENV. Docker registry pulls use the daemon's separate proxy configuration.

Compile creates a temporary `--network none` container from the download image. It builds tools, toolchain, packages and firmware, exports packages/targets/build.log/checksums to the host, then verifies the exported SHA256 file before removing the compile container. No compile image is produced or retained. On compile/export/checksum failure, the container is retained with its ID reported, protecting recoverable artifacts; inspect and explicitly remove it after recovery. Missing sources fail offline and must be added in prepare.

| Helper | Source | Target | Download image |
| --- | --- | --- | --- |
| lede | coolsnowwolf/lede f9dcc54b24e3f7fc7e8cd6db05f9e545eff67486 | ramips/mt7621/jdcloud_re-sp-01b-32m | lede-luan-download:jd01-32m |
| lede-luban | coolsnowwolf/lede f9dcc54b24e3f7fc7e8cd6db05f9e545eff67486 | ramips/mt7621/jdcloud_re-cp-02 | lede-luan-download:luban |
| openwrt-arm64 | OpenWrt v24.10.8 | armsr/armv8/generic | openwrt-luan-download:24.10-arm64 |
| openwrt-arm64-23.05 | OpenWrt v23.05.6 | armsr/armv8/generic | openwrt-luan-download:23.05-arm64 |

Override `DOWNLOAD_IMAGE`, `OUTPUT_DIR`, or `CONTEXT_ROOT`. Compile defaults to a timestamped firmware directory under the context root; an existing packages/targets directory is refused to prevent overwrites. Download images remain available for retries. The default context is this repository; Luan is fetched from public OpenLuan GitHub by the package Makefiles during prepare/download and verified by its fixed commit/archive hash. No `luan-latest-src` checkout, private credential, or Docker-side source tar re-packaging is needed. AES-GCM is built into LuaFan2, not a separate package. `build-private.sh` is a legacy prepare alias, not a credential-fetching workflow.

Builds do not modify my-openwrt or push repositories. Complex local clean-room tests/diagnostics remain outside the repository. The three listed targets were previously validated with older Luan releases; release13 has not yet been recompiled. A workspace-local LEDE x86_64 release8 workflow passed fresh offline compilation, export checks and independent PVE VM boot/reboot, DNS, service-page and 68 isolated-test checks. The x86/PVE workflow is not a shipped helper. Compile containers were removed after verified export; no compile images were retained. Full browser authentication and all business API flows are not covered. Feeds use rolling branches; bit-for-bit reproducibility is not claimed.
