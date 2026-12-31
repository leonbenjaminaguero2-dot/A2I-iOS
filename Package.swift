// swift-tools-version: 5.9
import PackageDescription
let package = Package(
    name: "A2I",
    platforms: [.iOS(.v16)],
    products: [.library(name: "A2I", targets: ["A2I"])],
    dependencies: [.package(url: "https://github.com/weichsel/ZIPFoundation.git", from: "0.9.19")],
    targets: [.target(name: "A2I", dependencies: ["ZIPFoundation"], path: "A2I")]
)
