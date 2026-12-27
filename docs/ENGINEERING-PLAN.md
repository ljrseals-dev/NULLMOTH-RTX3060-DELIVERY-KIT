# Engineering plan and patch boundaries

## 0. Source-of-truth and status

This kit pins upstream `main` at `9b26f2568be635f99f492371d9d409112d43a1a7`. The current repository owner controls implementation and merge. The connected GitHub identity has read-only access; this package makes no upstream branch, commit, PR, or release.

The earlier source review found existing implementation artifacts for timing fallback, flip completion, scaler learning, color controls, EDID override and hot-plug. This is not proof that every patch is applied in every build configuration. Reconcile build scripts and generated products before editing code.

## 1. Mandatory source reconciliation

1. Inspect `build/build_nvrm.sh`, `build/build_rm620.sh`, `build/build_kms620.sh`, `build/fb_build.sh`, and all patch application helpers.
2. Establish whether `610-display-completion.patch` and `620-color-range.patch` are applied exactly once, in the correct build variants, and whether generated source is stale.
3. Trace `tools/test_iop_l10r.c` to the actual NVAccel format dispatch and copy/conversion helper. Do not transplant a fork-only helper by name; compare signatures, stride/bytes-per-pixel, allocation bounds, surface ownership, and cache/coherency behavior.
4. Trace display mode selection from CoreGraphics mode to NVKMS detailed timing on first arm. A same-raster fallback does not fix a CG-mode/NVKMS mapping error.
5. Derive scaler admission from validated timing pixel clock and actual scaler/filter limits. Do not encode an RTX 3060-only magic number in shared paths.
6. Trace `getPixelFormats()` and `getPixelInformation()` together. 10-bit is accepted only if WindowServer sees a true 30-bit mode and the actual scanout format matches.
7. Record exact GSP firmware branch and SHA-256 from the fetched NVIDIA package. Never mix firmware versions across incompatible driver branches.

## 2. Patch design constraints

### l10r / ARGB2101010

- Add format handling only after confirming the actual source/destination format contracts.
- Validate width, height, row bytes, offsets, allocation length, alignment and overflow before copying.
- Preserve alpha semantics and color channel order.
- Unknown formats fail closed; no silent reinterpretation.
- Do not mark a frame complete until conversion/copy and required cache operations have completed.
- Keep a negative control for unknown format and malformed stride.

### First-arm 144 Hz timing

- Preserve the original CG mode identity and its NVKMS timing candidate.
- Require exact active raster and validated detailed timing.
- Make selection deterministic; do not mutate global timing state on a failed attempt.
- Log requested mode, selected timing, pixel clock, totals, refresh and rejection reason.
- Test the first arm after cold boot, not only a second modeset.

### GA106 scaler bandwidth

- Calculate a conservative load from source raster, output raster, pixel clock, refresh and filter taps/oversampling requirements available in the actual implementation.
- Reject unsafe candidates before commit.
- Keep the currently working boot mode available.
- Learn per-head/per-mode only through non-committing trials while the display is lit and idle.
- Never generalize GA106 observations to Turing/Ada/Blackwell without capability evidence.

### 10-bit mode exposure

- Align `getPixelFormats()`, `getPixelInformation()`, framebuffer surface format, and NVKMS output configuration.
- Distinguish capability advertisement from selectable mode enumeration.
- Do not advertise HDR10 merely because 10bpc is available.
- Test WindowServer mode enumeration and real monitor OSD/input status.

## 3. Build and verification

Build only on a supported macOS x86_64 toolchain. Apple Silicon M4 is not a valid host for this x86_64 kernel-driver hardware acceptance target. Run the upstream documented build scripts in their intended order after inspecting their prerequisites. Do not run destructive install steps during CI.

Host regression candidates (run only if present at the pinned revision):

```bash
python3 tools/test_fb_edid_override.py
python3 tools/test_fb_color.py
python3 tools/test_fb_scaler_limit.py
python3 tools/test_fb_timing_budget.py
python3 tools/test_fb_displayid_raster_offer.py
python3 tools/test_iop_flip_gate.py
python3 tools/test_iop_flip_outcome.py
python3 tools/test_flip_latch_counters.py
python3 tools/test_flip_asleep.py
python3 tools/test_flip_cache_epoch.py
```

`tools/test_iop_l10r.c` is a C test source, not a Python script. Inspect its build instructions and compile it with the same headers/defines as its target before claiming it passes.

The exact hardware acceptance matrix is in `manifest/acceptance-matrix.json`.

## 4. Boot profiles

Start from the repository README's baseline. Do not apply all experimental flags at once. Use one-variable-at-a-time diagnosis. See `BOOT-CONFIG.md`.

## 5. Integrity and release

- Verify upstream `SHA256SUMS` before installation.
- The upstream manifest applies to its packaged payload; this overlay has its own separate `SHA256SUMS`.
- Do not edit upstream checksums to silence a mismatch.
- Pin and verify GSP firmware independently.
- No Apple Developer ID requirement is added by this kit. Preserve upstream AMFIPass/AMFI policy; do not recommend disabling additional security controls beyond the project's documented requirements.
- Keep source license and NOTICE files with redistributed upstream source. This overlay is not a replacement license grant.

## 6. Evidence labels

- `WRITTEN — NOT COMPILED/RUN`: source or config authored but not compiled/executed.
- `NOT RUN`: test or hardware case not executed.
- `PASS`: only with exact command, output, environment, and artifact hash recorded.
- `INSUFFICIENT_EVIDENCE`: no reproducible proof or hardware log.
