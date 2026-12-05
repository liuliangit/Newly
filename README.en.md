# Newly

English · [简体中文](README.md)

A free, open-source Finder utility, continued from [MacNewFile](https://github.com/GarfieldFluffJr/MacNewFile).

## Features

- Create TXT, Markdown, Word DOCX, Excel XLSX and PowerPoint PPTX files.
- Open Terminal in the current folder and copy its path.
- Switch between English and Simplified Chinese from the menu bar; preferences persist.
- Consistent document icons and a monochrome brand icon in the menu bar.
- Quit the menu-bar host while keeping Finder actions enabled. No automatic host login launch.

## Install

Download the ZIP from this repository's Releases, move Newly.app to Applications and launch it once. Enable its Finder extension in System Settings → General → Login Items & Extensions (possibly under File Providers on macOS 27). Right-click empty space in a local folder or on the Desktop.

The package is universal (arm64 and x86_64). Intel has compile coverage only; no Intel hardware acceptance test has been performed.

The build is ad-hoc signed, not Apple notarized. If blocked, review the source and allow it through Privacy & Security, or build locally. Disabling Gatekeeper or SIP is not required.

## Build

Xcode 16+ with command-line tools is required. Deployment target: macOS 13+. Verified build environment: macOS 27.2.1; other versions have not been exhaustively tested.

```bash
git clone https://github.com/liuliangit/Newly.git
cd Newly
./scripts/build.sh
```

Output: `build/Build/Products/Release/Newly.app` and `build/release/Newly-3.2.6-macOS.zip`. Internal project and bundle identifiers retain their upstream names. Do not enable the original MacNewFile extension alongside this installation.

## Mounted volumes and sidebar icons (3.2.6)

Registering a mounted volume as a Finder Sync root can replace its sidebar icon with the containing app icon (FB16171915). Newly now monitors only the local filesystem and removes mount polling.

Local folders keep their context menu. External, disk-image and network volumes use the global Finder toolbar button instead of context-menu injection. Add **New File** through Finder → View → Customize Toolbar. The toolbar retains all five file types, Copy Path and Open Terminal. The extension remains `com.apple.FinderSync` even when System Settings lists it under File Providers.

Validated on an NFS mount: default disk icon in a fresh window with the extension enabled, one-click sidebar navigation, and actual TXT creation using the toolbar. Physical USB hardware has not been tested.

## Limits

FinderSync context menus may not appear in iCloud Drive, including cloud-synced Desktop/Documents. The extension is still a separate system-managed process after the host exits. DOCX/XLSX ZIP/XML and isolated creation checks passed. PPTX now uses a complete blank template, and actual generated output was opened successfully in WPS. Other Office versions still need compatibility testing. The extension retains upstream AppleScript creation and broad file-access permissions.

To uninstall, disable the extension in System Settings, quit Newly and remove the app. Optionally remove `~/Library/Application Support/Newly`.

## License and credits

[GPL-3.0](LICENSE). Upstream history and copyrights are retained. Thanks to Louie Yin (GarfieldFluffJr) and MacNewFile contributors. This fork is maintained by liuliangit. New code and maintainer-supplied brand icons are provided under GPL-3.0. System SF Symbols are used through system APIs, not redistributed as standalone assets.
