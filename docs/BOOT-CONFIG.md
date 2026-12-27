# OpenCore boot configuration notes

Use the NullMoth README for the baseline required by the exact release you install. The known baseline documented at the pinned source revision is:

```text
nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0
```

The README also documents `csr-active-config` data `<430A0000>`, `SecureBootModel=Disabled`, Lilu and AMFIPass. These settings are security-sensitive and must be reviewed against the exact macOS release and OpenCore setup. Do not copy unrelated SIP/BAR settings from another Hackintosh.

## Recovery profile

```text
-nvrmnoflip
```

Use to force the copy-scanout recovery path when zero-copy presentation is unstable.

## Isolated experimental flags

Only if the pinned build supports them and after checking its README/source:

```text
nvfbscalerprobe=1
nvfb10bit=1
nvfbbpc=10 nvfbformat=0 nvfbrange=1 nvfbvib=100
nvfbhotplugpoll=5
```

Do not enable these as one bundle during initial diagnosis. Add one at a time, record the exact boot-args string, and retain a known-good EFI backup. 10-bit/HDR acceptance requires actual WindowServer 30-bit mode enumeration, not merely a capability bit or a boot argument.

Do not inject NVRM/NVAccel/NVRMFB/NVRMAGDC a second time from `EFI/OC/Kexts` if installed by the project's Auxiliary Kernel Collection flow. Follow the exact release's install instructions.
