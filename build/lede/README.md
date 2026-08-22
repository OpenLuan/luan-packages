# LEDE Luan build

Run `sh luan-packages/build/lede/build.sh prepare`, then `sh luan-packages/build/lede/build.sh compile`.

Prepare starts from Ubuntu22.04 and clones coolsnowwolf/lede at f9dcc54b24e3f7fc7e8cd6db05f9e545eff67486. The included jd01-32m device patch is applied without using my-openwrt, an external prepared image, old dl cache or prebuilt toolchain. Full Luan/LuCI configuration is created before standard downloads; extra target/host dependencies are downloaded too. Unrelated feeds with recursive Kconfig definitions are not installed in the build tree. LuCI HTTPS uses `luci-ssl-openssl` and only `libustream-openssl`; prepare rejects competing mbedTLS/wolfSSL libustream variants to prevent overlapping `/lib/libustream-ssl.so` files.

Compile creates a temporary network-disabled container from `lede-luan-download:jd01-32m`, builds from source and exports packages, targets, build.log and SHA256 to a fresh host output directory. After export checksum verification the compile container is removed; no compile image is retained. A failed container is retained and identified for artifact recovery. Override OUTPUT_DIR for the destination.

See [build documentation](../README.md). From-scratch prepare, fresh network-disabled toolchain/package/firmware compilation, full export SHA256 verification and ten-package/firmware manifest checks have passed for this target. Both initramfs and sysupgrade images were exported, and the compile container was removed. Device boot, networking and LuCI/Luan service startup have not been validated. Complex local diagnostics and cleanup tooling are outside this repository.
