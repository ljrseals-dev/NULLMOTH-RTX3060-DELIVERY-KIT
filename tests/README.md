# Test classification

This package intentionally does not invent passing tests.

## Host-side tests

Run `scripts/run-host-regressions.sh` against the pinned source checkout. Missing scripts are reported as `NOT RUN`. Preserve stdout/stderr and exit status in the engineering evidence record.

## C test

`tools/test_iop_l10r.c` must be compiled using the upstream build context and headers. Do not treat it as a Python test or claim it passed merely because the file exists.

## Hardware-only tests

The following require a physical RTX 3060, supported x86_64 macOS installation, monitor, cable, and logs:

- macOS 26 compositor transition to l10r/ARGB2101010.
- Cold boot login and lock-screen stability.
- First-arm 144 Hz timing selection.
- GA106 1.5x downscale at 60 Hz versus 165 Hz.
- Actual 30-bit WindowServer mode enumeration and monitor-reported input format.
- Flip completion at native refresh and copy-path comparison.
- DP/HDMI hot-plug and boot-without-display recovery.
- Sleep/wake and prolonged load.

Record GPU PCI ID/VBIOS, driver commit, macOS build, OpenCore version, monitor model, EDID SHA-256, cable/connector, boot arguments, GSP firmware SHA-256, logs, and test duration.
