# macOS arm64 build notes (custom fork build)

Built 2026-12-07 natively on Apple Silicon macOS from upstream commit
`49654b1` (VERSION 0.1.42). No Docker/cross-compilation needed.

## Artifact

| File | Target | Size | MD5 |
|---|---|---|---|
| `macos/arm64/traceroute` | macOS 11+ (Apple Silicon, arm64) | 184K | `ba28e2fa03e18878df6c85690f05786c` |

Runtime dependency: `/usr/lib/libSystem.B.dylib` only (QUIC disabled, no
OpenSSL).

## How to rebuild

```sh
make traceroute DISABLE_OPENSSL=1
# binary lands in traceroute/traceroute
```

## Source fixes required for a macOS build

Upstream compiles fine on Linux, but two spots were missing `__APPLE__`
guards and broke the macOS build (both fixed in this branch):

1. `traceroute/mod-tcp.c` (five_tuple block in `tcp_send_probe()`): used the
   Linux-only `struct tcphdr.source`; on Apple the field is `th_sport`.
   Guarded consistently with the rest of the function.
2. `traceroute/traceroute.c` (packet-loss-violation early-exit path): called
   `sem_post()` unguarded, but on Apple the probe semaphore is a GCD
   `dispatch_semaphore` (`<semaphore.h>` is only included on Linux). Now uses
   `dispatch_semaphore_signal()`, matching the guarded call sites elsewhere
   in the same file.

## Platform notes

- `--tcpinsession` is not available on macOS by upstream design: the whole of
  `traceroute/mod-tcpinsession.c` is excluded via `#ifdef __APPLE__`
  ("TcpInsession is not supported on macOS"). The binary reports this
  gracefully at runtime.
- `--quic` is unavailable in this build (compiled with `DISABLE_OPENSSL=1`),
  same as the Ubuntu x86_64 builds.
- Probe modes need root on macOS (raw sockets), same as Linux:
  `sudo ./traceroute 1.1.1.1`.

## Verification

- `--version` prints 0.1.42.
- `--quic` reports "Traceroute QUIC is not available as this binary was
  compiled without openssl3 linking."
- `--tcpinsession` reports "Traceroute TCP InSession is not yet available on
  MacOS."
- Unprivileged run reports "You do not have enough privileges to use this
  traceroute method." (expected without sudo).
- `otool -L`: links only against libSystem.