# Postal 2 iOS file-inspector prototype

This repository contains an early SwiftUI interface and a small Unreal Engine 2 package-header reader. The app lets a user select a folder containing their own Postal 2 installation, find UE2 package files, and inspect basic package metadata.

No Postal 2 game data is included. This prototype does not launch or play the game; a playable iOS port would still need a compatible UE2 runtime and the required platform-specific engine work.

## Project files

- `ContentView.swift` — folder picker, local package-file listing, and package inspection UI.
- `ue2_loader.cpp` / `ue2_loader.hpp` — C++ UE2 package summary parser.
- `UE2Bridge.h` / `UE2Bridge.mm` — Objective-C++ bridge to the parser.

The Swift, Objective-C++, and C++ files need to be added to an iOS app target with the appropriate bridging/build settings. No Xcode project or build configuration is included yet.
