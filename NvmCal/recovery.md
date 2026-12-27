# Recovery
Use a known-good OpenCore EFI backup. Remove only experimental nvfb10bit/nvfbbpc/nvfbformat/nvfbrange/nvfbvib arguments that you added. The pinned driver contains the -nvrmnoflip copy-scanout recovery path; test it as an isolated argument if zero-copy flips are implicated.

Do not overwrite SIP, SecureBootModel, BAR, or unrelated NVRAM settings. Restore the exact EDID backup created by NvmCal if the failure followed an override. Do not duplicate NVRM/NVAccel/NVRMFB/NVRMAGDC when installed through an Auxiliary Kernel Collection. Do not install unknown kexts or automatically disable SIP/Secure Boot.

Conservative reference arguments (verify against the installed release):
```
nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0
```
