# Ubuntu x86_64 build notes (custom fork build)

Built 2026-12-07 from upstream commit `49654b1` (VERSION 0.1.42) on an
Apple Silicon macOS host via Docker (OrbStack, `linux/amd64` platform).

## Artifacts

| File | Target | glibc baseline | Size | MD5 |
|---|---|---|---|---|
| `ubuntu20/x86_64/traceroute` | Ubuntu 20.04 | GLIBC_2.14 | 336K | `9187a0b0245cac372ec07762828e3dbf` |
| `ubuntu22/x86_64/traceroute` | Ubuntu 22.04 | GLIBC_2.34 | 328K | `447948df924cc2f84ffcfda7918e101d` |
| `ubuntu24/x86_64/traceroute` | Ubuntu 24.04 | GLIBC_2.38 | 320K | `667b15b6eb755e0f3371388bebe84541` |

Note: `ubuntu24/x86_64/traceroute` replaces the upstream prebuilt binary on
this branch. The upstream prebuilt is QUIC-enabled; these builds are not.

## Build configuration

- **QUIC disabled** (`make traceroute DISABLE_OPENSSL=1`): the `--quic` mode
  is unavailable in these binaries (it reports a clear error if used). All
  other modes (UDP/ICMP/TCP SYN/DCCP/raw, InSession, TOS/DSCP/ECN reporting,
  path MTU discovery, AS lookups, MPLS) are unaffected.
- Consequence: **no libssl/libcrypto runtime dependency** — the binaries only
  need glibc + libm/libpthread, so they are portable across these Ubuntu
  releases (and any newer distro whose glibc >= the baseline above).
- Built per-distro so each binary carries its distro's glibc baseline. The
  ubuntu20 binary (GLIBC_2.14) additionally runs on 22.04/24.04; the
  ubuntu22/ubuntu24 binaries require their respective glibc versions.

## How to rebuild

Each platform has a Dockerfile under `build/ubuntu20|x86_22|x86_24/x86_64/`.
On Linux hosts the upstream `build/build.sh` works as-is (note: it does not
know the `ubuntu20`/`ubuntu22` platforms; extend its `platform_info` case or
use the helper below). On macOS, `build.sh` fails because BSD `getopt` lacks
`--long`; use the included helper instead:

```sh
cd build
./build_one.sh ubuntu20 x86_64   # also: ubuntu22, ubuntu24
# binary lands in binaries/<platform>/x86_64/traceroute
```

## Verification

Each binary was executed inside a clean `ubuntu:20.04` / `ubuntu:22.04` /
`ubuntu:24.04` container (amd64): `--version` prints 0.1.42, a real
2-hop traceroute to 1.1.1.1 succeeds, and `--quic` reports
"Traceroute QUIC is not available as this binary was compiled without
openssl3 linking." No `libssl`/`libcrypto` references remain in the binaries.

## Runtime notes

- UDP/ICMP modes work as an unprivileged user; TCP SYN mode needs root or
  `sudo setcap cap_net_raw+ep traceroute`.