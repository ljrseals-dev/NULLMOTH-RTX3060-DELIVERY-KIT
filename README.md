# NullMoth RTX 3060 Display Engineering Delivery Kit

**Package type:** pinned-source handoff + acceptance/verification overlay. This is NOT a full copy of the upstream driver source and does not contain built kexts, GSP firmware, or an installable driver package.

## Ground truth

- Repository: https://github.com/nullmoth/nvidia-macos-driver
- Branch: `main`
- Pinned commit: `9b26f2568be635f99f492371d9d409112d43a1a7`
- Commit date reported by GitHub: 2026-12-18
- Repository access observed for this task: read-only
- Upstream changes made: none
- New PR/branch/commit: none

The pin is intentional. Do not silently substitute a newer `main`; reconcile changes and regenerate the manifest first.

## What this kit contains

- `manifest/upstream-source.json`: pinned repository identity, known subsystem paths, build/test entry points, and explicit verification gaps.
- `manifest/acceptance-matrix.json`: RTX 3060 acceptance cases including l10r/ARGB2101010, first-arm high-refresh timing, GA106 scaler bandwidth, 10-bit mode enumeration, flips, EDID, and hot-plug.
- `docs/ENGINEERING-PLAN.md`: source reconciliation and safety gates.
- `docs/BOOT-CONFIG.md`: conservative baseline and isolated troubleshooting profiles.
- `scripts/materialize-upstream.sh`: clones and checks out the exact upstream commit, verifies source identity, then places this overlay beside the checkout.
- `scripts/run-host-regressions.sh`: runs only existing upstream host tests that are present; reports missing tests as NOT RUN and fails closed.
- `tests/README.md`: describes hardware-only cases that cannot be established by host tests.
- `SHA256SUMS`: integrity manifest for this delivery kit.

## Materialize the full upstream checkout

On a machine with Git and network access:

```bash
./scripts/materialize-upstream.sh /path/to/workspace
```

The script creates `/path/to/workspace/nvidia-macos-driver` at the exact commit above and copies this overlay to `nvidia-macos-driver/RTX3060-DELIVERY-KIT/`.

## Run host regressions

From the materialized upstream checkout:

```bash
cd /path/to/workspace/nvidia-macos-driver
./RTX3060-DELIVERY-KIT/scripts/run-host-regressions.sh .
```

A missing test is reported as `NOT RUN`; it is not counted as a pass. This script does not build kexts and does not emulate macOS WindowServer, NVKMS, display hardware, or GPU firmware.

## Release gate

Do not merge or deploy changes based only on this kit. Require:

1. Source/build-chain reconciliation for all relevant patch files.
2. Host tests with captured output.
3. macOS 15 and macOS 26 build evidence on supported Intel/x86_64 build hosts.
4. RTX 3060 hardware acceptance, including a recovery path.
5. SHA-256 verification of firmware and release payloads.

See `docs/ENGINEERING-PLAN.md`.
