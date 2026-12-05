# Sidebar-volume regression: 2026-12-05

## Cause

Installed 3.2.5 declares `com.apple.FinderSync`, principal class `FinderSync`; it is not an NSFileProvider extension. Directly registering mounted volume roots invokes the Finder Sync root sidebar-icon behavior. References:
- https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Finder.html
- https://github.com/feedback-assistant/reports/issues/590

## Decision

Only `/` is registered. No mount enumeration, volume-root registration, or polling timer. An experiment registering the mount's parent restored its icon but did not restore context-menu coverage across the NFS mount boundary; that approach was discarded. Mounting is not changed. Mounted-volume actions remain available through the always-available Finder toolbar item.

## Observed acceptance

- Baseline: new Finder window displayed Newly artwork for an NFS volume.
- Patched extension enabled: fresh Finder window showed the system external-drive symbol instead.
- One sidebar click opened the NFS mount with no remount.
- Local folder context menu retained five creation types; TXT was actually created.
- NFS root and child no longer have Newly context-menu injection (documented scope change).
- Added New File to the Finder toolbar; it persisted into a fresh window, listed all five types, and created a TXT in a temporary NFS subfolder. The NFS operation completed slowly.
- MonitoringPolicy test calls the actual updateDirectoryURLs implementation and checks that only `/` is registered, with no repeated setter call for unchanged roots.
- Universal build and strict/deep ad-hoc signature validation pass. Physical USB and SMB creation are not hardware-tested.

No screenshot with user folder names is included in this public report.
