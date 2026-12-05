# Changelog

## 3.2.6 — 2026-12-05

- Fix mounted-volume sidebar icons being replaced by Newly artwork.
- Stop claiming mounted volume roots and remove the mount polling timer.
- Local context menus stay available; mounted volumes use the global Finder toolbar button. This is a deliberate scope change to avoid the macOS Finder Sync icon bug.
- Add regression checks for actual monitoring registration and unchanged-root updates.


## 3.2.5 — 2026-11-15

- Fix PPTX files rejected by WPS: copy a bundled complete one-slide blank template instead of generating partial XML.
- Fail rather than overwrite if a destination is claimed concurrently.
- Add package-relationship regression validation to builds.
- Verified real generated output opens in WPS Office.

## 3.2.4 — 2026-11-15

First public Newly snapshot, based on MacNewFile (baseline 9ae35d2).

- Newly name and maintainer-supplied blue-green app artwork.
- English/Simplified Chinese selection, shared with the Finder extension.
- Five creation types: TXT, Markdown, DOCX, XLSX, PPTX. Apple iWork creation removed.
- Terminal opening through NSWorkspace and safer AppleScript path encoding.
- Unified file icons and explicit dark/light Finder menu colors.
- Original brand silhouette retained in the menu bar, with reduced padding.
- Quitting the host preserves Finder actions; automatic login launch removed.

See README for validation limits and inherited implementation constraints.
