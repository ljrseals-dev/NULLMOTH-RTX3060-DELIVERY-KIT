# Acceptance classification

| Capability | Source/host evidence | Hardware evidence |
|---|---|---|
| Runtime sysctl names and integer semantics | Pinned source inspected | NOT RUN |
| Vibrance UI-to-driver translation | Unit test authored | NOT RUN |
| Partial writes and read-after-write | Implementation authored | macOS execution NOT RUN |
| ICC structural parsing | Implementation authored | ColorSync runtime NOT RUN |
| ICC activation | Manual System Settings workflow only | NOT CLAIMED |
| EDID structural validation | Unit tests authored | NOT RUN |
| EDID physical identity match | Driver enforces nvrmEdidSameDisplay | Re-probe NOT RUN |
| RTX 3060 10-bit output | Not claimed | NOT RUN |
| macOS 15/26 app build | CI configured | NOT RUN until runners execute |
| ZIP and SHA-256 | CI packaging script | NOT RUN until runner executes |

Do not promote any item to PASS without command output, runner identity, commit SHA, and artifact digest.
