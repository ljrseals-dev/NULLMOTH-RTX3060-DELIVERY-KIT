public enum Recovery {
 public static let conservative="nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0"
 public static func instructions()->String {
  """
  NvmCal recovery
  1. Boot a known-good OpenCore EFI backup.
  2. Remove only experimental nvfb10bit/nvfbbpc/nvfbformat/nvfbrange/nvfbvib arguments you added.
  3. For zero-copy presentation faults, test -nvrmnoflip as an isolated recovery argument; the pinned source contains the copy-scanout path.
  4. Do not overwrite SIP, SecureBootModel, BAR, or unrelated NVRAM settings.
  5. Restore the exact EDID backup created by NvmCal if the failure followed an override.
  6. Preserve logs and record macOS, GPU, driver, monitor, cable, and boot arguments.
  Conservative reference arguments (verify against installed release):
  \(conservative)
  """
 }
}
