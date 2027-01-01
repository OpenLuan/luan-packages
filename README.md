# luan-packages

OpenWrt feed packages for running [Luan](https://github.com/OpenLuan/luan) with LuaFan2 and Lua 5.3. This repository provides package definitions, compatibility patches, a LuCI management interface, and download/offline-build helpers.

## Packages

| Package | Purpose |
| --- | --- |
| `luan` | Luan application, web assets, native file scanner, UCI configuration and procd service |
| `luafan2` | LuaFan2 runtime with OpenSSL, curl, zlib, SQLite and built-in AES-GCM with AAD |
| `luafilesystem53` | Independent LuaFileSystem module built for Lua 5.3 |
| `luci-app-luan` | LuCI service controls and Luan configuration under **Services → Luan** |
| `lsqlite3` | Lua 5.3 SQLite binding |
| `lzlib` | Lua 5.3 zlib binding, using the luafan fork |
| `lbase64` | Base64 encoding and decoding |
| `lua-iconv` | Charset conversion, linked with GNU libiconv for encodings such as GBK |
| `lua-openssl` | OpenSSL binding for Lua 5.3 |
| `lua-lmd5` | Digest modules for Lua 5.3 |

Upstream revisions and SHA256 hashes are declared in the package Makefiles. The current Luan package is `1.0-17`, pinned to public OpenLuan commit `79aa5dc161414f12968eabfa9bf6b2ab828dd8d3`; its GitHub codeload archive hash is `ca1f532049a2d2813be44a4c7f1b72e49448c0e7fc679571af500a7343252bf5`. LuaFan2 is `2.0.0-5`, pinned to `c36355afef71522d258c42f373ea65984de2b146`; its GitHub codeload archive hash is `a58eaa061d963fbe0ca491e2fd82866d4d4c9fc73d6806a43880b3a4e6dc123a`. OpenWrt prepare/download fetches and verifies the public source archive; compile remains network-disabled. PVE testing reuses VM103 exclusively; temporary VMs104/105 were removed, and VM103's original disks and snapshots remain available for rollback.

The required OpenSSL and digest bindings are included here; the separate `luafan-packages` feed is not required. AES-GCM is built into LuaFan2, so no separate `lua-gcm` or `gcm.so` package is needed.

## Supported build helpers

Use the helpers in the current checkout. Do not infer helper compatibility from a repository branch name or reuse compiled toolchains across OpenWrt releases.

| Helper | Source baseline | Target | Download image |
| --- | --- | --- | --- |
| `build/lede/` | coolsnowwolf/lede `f9dcc54b24e3f7fc7e8cd6db05f9e545eff67486` | `ramips/mt7621/jdcloud_re-sp-01b-32m` (MIPS little-endian) | `lede-luan-download:jd01-32m` |
| `build/openwrt-arm64/` | OpenWrt `v24.10.8` | `armsr/armv8/generic` (AArch64) | `openwrt-luan-download:24.10-arm64` |
| `build/openwrt-arm64-23.05/` | OpenWrt `v23.05.6` | `armsr/armv8/generic` (AArch64) | `openwrt-luan-download:23.05-arm64` |

The LEDE helper includes the JD01-32M device patch and selects `luci-ssl-openssl`. It rejects competing libustream TLS variants to prevent overlapping installation files.

### GitHub Actions

Every push to `main` triggers `.github/workflows/build-firmware.yml` and
builds the LEDE `jdcloud_re-sp-01b-32m` image end to end on `ubuntu-latest`
runners. `workflow_dispatch` lets you pick a build profile instead:

| Profile | Baseline | Target | Artifact |
| --- | --- | --- | --- |
| `lede-jd01-32m` | coolsnowwolf/lede `f9dcc54b2` | `ramips/mt7621/jdcloud_re-sp-01b-32m` | `lede-jd01-32m-firmware` |
| `openwrt-24.10-arm64` | OpenWrt `v24.10.8` | `armsr/armv8/generic` | `openwrt-24.10-arm64-firmware` |
| `openwrt-23.05-arm64` | OpenWrt `v23.05.6` | `armsr/armv8/generic` | `openwrt-23.05-arm64-firmware` |
| `all` | all of the above (parallel jobs) | | |

Each profile runs as an independent matrix job: a from-scratch `download`
stage followed by an offline `--network none` compile, uploading `packages/`,
`targets/`, the matching `OpenWrt-SDK` tarball under `sdk/` (for building
out-of-tree ipk packages against that build), and generated SHA256 checksums,
retained for 30 days. Adding a new baseline/target combination means adding a
`build/<helper>/Dockerfile` with the same `download` + `compile` stage layout
and one entry each in the workflow's `resolve` and profile-mapping steps.

### Source context

The package definitions fetch the public OpenLuan source from GitHub at a
fixed commit during the normal OpenWrt `prepare`/`download` stage. The
compile stage runs with `--network none` and consumes the cached source
archive and its verified `PKG_MIRROR_HASH`; no local private checkout,
GitHub token, or Docker-side source re-packaging is required.

The pinned source is `79aa5dc161414f12968eabfa9bf6b2ab828dd8d3` and the
GitHub codeload archive SHA256 is
`ca1f532049a2d2813be44a4c7f1b72e49448c0e7fc679571af500a7343252bf5`.

### Prepare, then compile offline

Run from this repository's root:

```sh
# Choose one target; this example builds OpenWrt 24.10 ARM64.
sh build/openwrt-arm64/build.sh prepare
sh build/openwrt-arm64/build.sh compile

# Other helpers use the same commands:
# sh build/lede/build.sh prepare
# sh build/lede/build.sh compile
# sh build/openwrt-arm64-23.05/build.sh prepare
# sh build/openwrt-arm64-23.05/build.sh compile
```

- **Prepare:** starts from Ubuntu 22.04, installs host dependencies, fetches the OpenWrt tree/feeds and the pinned public OpenLuan source through standard package download rules, selects the complete target/package configuration, and downloads extra target/host dependencies. It does not compile the cross-toolchain or firmware. `download` is an alias for `prepare`.
- **Compile:** creates a temporary container with `--network none`, builds tools, the cross-toolchain, packages and firmware, exports results, verifies the exported SHA256 checksums, then removes the container. It does not create or retain a compile image.
- **Failure:** the container is retained for recovery if compilation, export or checksum verification fails. Inspect the reported container ID before removing it. Missing sources must be added during prepare, not downloaded by opening the compile container's network.

Optional settings:

```sh
BUILD_PROXY=http://proxy.example:8080 sh build/lede/build.sh prepare
OUTPUT_DIR=/path/to/new-output sh build/lede/build.sh compile
```

`DOWNLOAD_IMAGE` overrides the image tag; `CONTEXT_ROOT` overrides the source context. Output defaults to a timestamped directory under the context's `firmware/` directory. Existing `packages/` or `targets/` output directories are rejected to avoid overwrites. Download images remain available for retries.

Proxy settings are passed as Docker build arguments, not persisted as image environment variables. Docker registry pulls use the daemon's separate proxy configuration. Source download caches may be shared when filenames and hashes match; target configuration and compiled toolchains must remain isolated.

Exported results include `packages/`, `targets/`, `build.log`, `checksums.sha256` and `checksum-validation.log`. See [build documentation](build/README.md) for details.

## Installing and running Luan

Add this repository to the build tree as a feed or local package directory. For full-image builds, select the Luan core packages:

```text
CONFIG_PACKAGE_luan=y
CONFIG_PACKAGE_luci-app-luan=y
```

The optional browser fingerprint binding is built from the same `luan` source package but remains a separate IPK. Select it explicitly when building:

```text
CONFIG_PACKAGE_lua-curlimp=m
```

Its package dependencies select `libcurl-impersonate` and the required runtime libraries. Building `luan` alone does not select curlimp and does not increase the base package footprint.

Select additional bindings such as `lbase64`, `lsqlite3` and `lua-iconv` as required; the supplied helpers select all ten packages. The legacy LuCI interface also requires Lua compatibility support, which the helpers select.

For an existing system, install IPKs built for its exact architecture and compatible OpenWrt release/kernel. Do not mix Lua 5.1 and Lua 5.3 native modules or install another architecture's packages.

Use the procd service rather than the system `lua` command:

```sh
/etc/init.d/luan enable
/etc/init.d/luan start
/etc/init.d/luan restart
/etc/init.d/luan stop
logread -e fan
```

The default endpoint is `http://<device-address>:8080/`. LuCI provides service controls and configuration at **Services → Luan**. The system `/usr/bin/lua` may be Lua 5.1; Luan's service explicitly uses `/usr/bin/fan` with Lua 5.3 module paths.

### Configuration

Configuration is stored in `/etc/config/luan`, section `main`:

| Option | Default | Purpose |
| --- | --- | --- |
| `enabled` | `1` | Enable service startup |
| `host` | `0.0.0.0` | HTTP bind address |
| `port` | `8080` | HTTP port |
| `workdir` | `/usr/local/share/luan` | Application directory and writable workspace location |
| `webroot` | `web` | Web root supplied to the runtime |
| `sqlite_wal` | `0` | Use SQLite WAL mode (`1`) or DELETE mode (`0`) |
| `activation_key` | Empty initially | Generated and persisted by the init script when empty |
| `jwt_secret` | Empty initially | Generated and persisted by the init script when empty |

For example:

```sh
uci set luan.main.port='8080'
uci commit luan
/etc/init.d/luan restart
```

SQLite WAL mode is disabled by default for OpenWrt flash compatibility. Enable `sqlite_wal` only when the work directory is on a local filesystem with reliable shared-memory mapping and locking, such as ext4, f2fs, btrfs, UBIFS, or tmpfs. Keep it disabled on JFFS2, NFS, CIFS/SMB, and other network filesystems. The upstream Luan runtime validates the mode and automatically falls back from WAL to DELETE when the filesystem returns SQLite I/O errors.

## Filesystem layout and dependencies

| Location | Contents |
| --- | --- |
| `/usr/local/share/luan/` | Application Lua files, providers, handlers, services, web assets, manifest, unit tests and runtime configuration |
| `/usr/local/share/luan/workspaces/` | Runtime workspace data, created by the service |
| `/usr/local/share/luan/tmp/` | Runtime temporary data |
| `/usr/bin/fan`, `/usr/bin/fan.so` | LuaFan2 executable and adjacent native module |
| `/usr/local/share/lua/5.3/` | LuaFan2 helpers and Webase compatibility modules |
| `/usr/local/lib/lua/5.3/` | Native file scanner, independent LFS53 and other package-defined bindings |
| `/etc/init.d/luan`, `/etc/config/luan` | procd service and UCI settings |
| `/usr/lib/lua/luci/` | LuCI controller, model and views |

Module locations vary by binding; the init script sets the required Lua 5.3 search paths. LuaFan2 does not embed LFS, and the official Lua 5.1 LFS package cannot replace `luafilesystem53`.

Dependencies include the standard OpenWrt Lua 5.3, SQLite, OpenSSL, zlib, GNU libiconv, curl and libevent packages. SQLite is the supported database backend in this build; MariaDB support is disabled and Redis/MariaDB server packages are not included. Browser TLS impersonation (`curlimp`) is not bundled by default: the optional experimental [`libcurl-impersonate` and `lua-curlimp` packages](libcurl-impersonate/README.md) build it from source. LEDE x86_64 IPKs passed offline compilation, export/ELF checks and basic mixed HTTP/HTTPS, concurrent-request and cleanup regressions; other architectures and full browser fingerprint equivalence remain unverified. The `gh` CLI is not bundled.

`git` is optional for Git MCP and Git-based cloning. `nginx` is optional for reverse proxying/TLS; Luan serves HTTP itself and does not disable an independently configured nginx service. The obsolete `SERVICE_WORKERS` setting is not passed by the init script; this does not remove LuaFan2's independent worker/thread support.

## Validation and limitations

- All three repository helpers passed from-scratch network-disabled full-image compilation, complete exported checksum verification and ten-package/firmware manifest checks with Luan release7. Their source pins have since advanced to Luan release17 and LuaFan2 release5; new MIPS/ARM64 full-image builds have not been rerun.
- The OpenWrt 24.10 and 23.05 ARM64 exported root filesystems passed native-module checks and 68 isolated Luan tests each. These checks do not establish full ARM device/VM boot or networking behavior.
- A separate workspace-local LEDE x86_64 workflow reused verified source downloads, built a fresh toolchain offline, and produced BIOS/EFI images. A fresh PVE VM passed boot/reboot, DHCP/DNS, LuCI and Luan login-page checks, native module checks and 68 isolated tests. The x86/PVE scripts are not shipped as repository build helpers; full browser authentication and all business API flows were not tested.
- Official feeds use rolling branches, so bit-for-bit reproducibility is not claimed. Successful compilation is not a substitute for device-specific boot and upgrade validation.

Licensed under [MIT](LICENSE).
