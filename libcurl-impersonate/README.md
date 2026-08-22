# Optional curlimp packages (experimental)

`libcurl-impersonate` and `lua-curlimp` are optional OpenWrt packages. The
`luan` package does not depend on them, and existing firmware configurations
are not changed to select them automatically.

## Source and dependencies

The library builds lexiforest/curl-impersonate **2.2.3** from the pinned source
archive and its matching curl/BoringSSL/HTTP2/HTTP3/compression/DNS dependencies.
All archives have SHA256 declarations in the package Makefile. OpenWrt's
prepare/download step populates `dl/`; the LEDE helper explicitly invokes
`package/luan/libcurl-impersonate/download` even when curlimp is not selected
in the firmware, so CMake's second-level archives are present before the
network-disabled compile stage. Compile uses only local `file://` dependency
archives with networking disabled. No prebuilt browser library is used.

The Lua binding uses the same pinned public OpenLuan GitHub commit as the
current `luan` package, compiling only `curl-impersonate/luacurlimp.c`.
OpenWrt prepare/download fetches and verifies the source archive; compile
uses the cached archive with networking disabled. LuaFan2 exports its
matching target `fan.so` and headers through `Build/InstallDev`.

The library has its own name/SONAME and hides private static dependency
symbols. It must not overwrite system `libcurl`, `libssl`, or `libcrypto`, and
must not be injected with `LD_PRELOAD`. Runtime coexistence with `fan.http`
still needs target testing; different filenames alone do not establish safety.

## Selection and installation

Select `lua-curlimp` explicitly as a module (`m`) or built-in package (`y`)
in the OpenWrt configuration. It is defined in the shared `luan` source
package but produces an independent IPK; its package dependencies select
`libcurl-impersonate`, `libstdcpp6` and the other runtime libraries.
Installing or building `luan` alone does not select curlimp and does not
increase the base package footprint.

make package/luan/prepare V=s
make package/luan/compile V=s

Feed paths can vary; use the actual package path installed in your tree.
Install matching target/release IPKs with dependencies from a compatible
package repository, then restart Luan:

```sh
opkg install lua-curlimp
/etc/init.d/luan restart
```

`opkg install lua-curlimp` assumes the package is indexed in your repository;
for local files, install the generated library and binding IPKs together.
Luan caches native capability detection, so restarting the service is required.
The binding can also be used from LuaFan without installing the Luan service.

## Current validation boundary

Source-built LEDE x86_64 IPKs passed a network-disabled build and final
checksum/layout/ELF validation. Target x86_64 container tests passed local
ordinary/fingerprint request alternation in both orders, 16 mixed concurrent
requests, 16 in-flight-transfer teardown, certificate-verified HTTPS with
ordinary and fingerprinted clients, and explicit cleanup. TLS echo signatures
differed from ordinary curl; full browser TLS/HTTP2 equivalence is not claimed.

OpenWrt strips RUNPATH, so the binding installs
`/usr/lib/fan.so -> ../bin/fan.so` without copying another runtime. A package
patch fixes socket state lifetime during multi cleanup: cached TLS connection
close callbacks must run before remaining socket states are freed. The prior
HTTPS exit crash was reproduced and the patched regression exited normally.

No VM103 deployment or other architecture/release validation has been done.
BoringSSL support is not assumed to cover all OpenWrt architectures. Proxy,
streaming cancellation and timeout coverage still need broader tests. These
remain optional experimental packages, not default firmware dependencies.

The redirect integration fix is carried as patches in the shared `luan`
source package (release 11); the resulting binding remains the separate
`lua-curlimp` IPK. The binding uses libcurl native following only when
`follow_redirects=true`; the limit is 5 by default (`max_redirects` accepts
integers 0–100). Redirect protocols are restricted to HTTP/HTTPS. Automatic
following with `X-Internal-Token` is rejected before I/O; custom application
secrets in other headers must not be used on untrusted redirect chains.
not be used on untrusted redirect chains. The new versions passed a
network-disabled LEDE x86_64 build, ELF/hash validation, native redirect
and packaged tool tests, mixed concurrency/teardown and verified HTTPS
with explicit cleanup. PUT bodies require POSTREDIR 301/302 because
POSTFIELDS internally uses POST state; PUT 303 still becomes GET.
Final artifacts and detailed boundaries are recorded in the workspace
`firmware/curlimp-redirect-lede-x86-64/VALIDATION.md`. Other architectures
and the ordinary client's full manual redirect logic were not validated.

Before production use, verify ELF dependencies/export scope, CA verification,
profile support (including chrome150), ordinary and fingerprinted requests in
both load orders, concurrent requests, streaming cancellation, timeout and
16 in-flight-transfer teardown. HTTP 200 or a changed User-Agent is not proof
of a matching TLS/HTTP2 fingerprint, nor a guarantee against bot challenges.
