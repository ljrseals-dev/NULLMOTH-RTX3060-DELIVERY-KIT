# NvmCal
Swift 6 macOS utility for NullMoth display output controls, ICC inspection/installation, and EDID validation.

Pinned upstream: nullmoth/nvidia-macos-driver at 9b26f2568be635f99f492371d9d409112d43a1a7.
Verified facts: BPC 0/6/8/10/12; format 0 RGB, 1 YCbCr422, 2 YCbCr444, 3 auto; range 0 auto, 1 full, 2 limited; vibrance sysctl -100...100. UI vibrance 0...200 translates by subtracting 100. EDID override filename follows upstream raw-byte VVVV-PPPP.bin convention.

Build: swift build -c release && swift test

CLI: nvmcal status [--json]; sudo nvmcal set --bpc 8 --format rgb --range full --vibrance 100; sudo nvmcal reset; nvmcal icc list; nvmcal icc install profile.icc [--allow-lut]; nvmcal icc activate profile-name; nvmcal edid check display.bin; sudo nvmcal edid install display.bin; nvmcal verify --json.

Only explicitly supplied CLI settings are changed. Reset selects automatic runtime values and does not remove boot arguments. ICC installation is not display activation; select the installed profile manually in System Settings. EDID install is root-only, atomic, and backs up an existing destination. The driver independently checks physical-display identity.

The GUI runs unelevated. EDID install is delegated to an explicit sudo CLI command; no automatic elevation occurs. No helper daemon, telemetry, runtime downloads, private frameworks, driver modifications, SIP/Secure Boot changes, or hardware acceptance claims. Unit tests and CI execution are pending until actual macOS runners execute them.
