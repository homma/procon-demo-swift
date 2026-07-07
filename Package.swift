// swift-tools-version: 6.3

import PackageDescription

// # Targets

// ## lib target

// ### SDL3
let sdl3_path = "sdl3"
let sdl3_target = Target.systemLibrary(name: sdl3_path)

// ### GamepadMotion
let gpmotion_path = "gpmotion"
let gpmotion_target = Target.target(
  name: gpmotion_path, swiftSettings: [.interoperabilityMode(.Cxx)])

// ## exec target
let exec_path = "app"
let sdl3_dependency = Target.Dependency.target(name: sdl3_path)
let gpmotion_dependency = Target.Dependency.target(name: gpmotion_path)
let exec_dependencies = [sdl3_dependency, gpmotion_dependency]
let exec_target = Target.executableTarget(
  name: exec_path, dependencies: exec_dependencies, cSettings: [.define("GL_SILENCE_DEPRECATION")],
  swiftSettings: [.interoperabilityMode(.Cxx)])

// ## targets
let targets = [exec_target, sdl3_target, gpmotion_target]

// # Products

// ## app product
let app_name = "myapp"
let app_targets = [exec_path]
let app_product = Product.executable(name: app_name, targets: app_targets)

// ## products
let products = [app_product]

// # Platform

// ## SDL3 binary is built for macOS 26.0
let version = SupportedPlatform.MacOSVersion.v26
let platform = SupportedPlatform.macOS(version)
let platforms = [platform]

// # Package

let package = Package(name: app_name, platforms: platforms, products: products, targets: targets)
