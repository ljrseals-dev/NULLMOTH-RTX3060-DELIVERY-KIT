// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "NvmCal", platforms: [.macOS(.v15)],
 products: [.executable(name: "nvmcal", targets: ["nvmcal"]), .executable(name: "NvmCalApp", targets: ["NvmCalApp"])],
 targets: [.target(name: "NvmCalCore", path: "Sources/NvmCalCore"), .executableTarget(name: "nvmcal", dependencies: ["NvmCalCore"], path: "Sources/nvmcal"), .executableTarget(name: "NvmCalApp", dependencies: ["NvmCalCore"], path: "Sources/NvmCalApp"), .testTarget(name: "NvmCalCoreTests", dependencies: ["NvmCalCore"], path: "Tests/NvmCalCoreTests")])
