# WiiM Shortcuts: notes and lessons

Updated 2026-12-06.

## Device
- Address the amp by its mDNS name, `<device-name>.local` (the name from the WiiM Home app, spaces → hyphens). It survives IP changes and works with `curl -k`, because the certificate check is skipped. A fixed IP plus a DHCP reservation also works.
- HTTP API: `https://YOUR-WIIM-NAME.local/httpapi.asp?command=...`. HTTPS only (port 80 closed).
- Switch to HDMI eARC: `setPlayerCmd:switchmode:HDMI` → returns `OK`. `getPlayerStatus` reports `mode` 49 when on HDMI (mode 1 = streaming).
- Each input keeps its own volume (53 on streaming dropped to 29 on HDMI).

## Why native Shortcuts fails
- The amp's certificate is self-signed, CN=www.linkplay.com, with no SAN. iOS "Get Contents of URL" rejects it ("certificate is invalid") and has no way to skip the check.
- Trusting the cert on the phone does not help: the hostname (IP) doesn't match, and iOS needs a SAN.
- UPnP on port 49152 is plain HTTP but has no input-switch action.
- The WiiM Home app adds no Shortcuts actions.

## Working approach: a-Shell mini
- Action: a-Shell mini → Execute Command, `curl -k -s -o /dev/null "<url>"`, "Open the app" = no (run in extension).
- Run the curl once inside the a-Shell mini app first so iOS shows the Local Network prompt. Without it, the action fails with curl exit 7 (couldn't connect).
- `-o /dev/null` hides the `OK` response.

## Building .shortcut files by hand
- Source: [src/wiim-source-tv.plist](../src/wiim-source-tv.plist). Build: `./build.sh` (add `--open` to import). Output goes to `dist/`.
- The file name sets the shortcut's name.
- a-Shell action as it appears in a working shortcut:
  - `WFWorkflowActionIdentifier`: `AsheKube.app.a-Shell-mini.ExecuteCommandIntent`
  - params: `command` (string), `openWindow` (`"close"` = run in extension; also `default`, `open`), `ShowWhenRun` false.
  - Do NOT add `IntentAppDefinition` or `keepGoing`; the version with those imported as "Unknown Action".
  - Parameter names come from `Base.lproj/Intents.intentdefinition` in github.com/holzschu/a-shell.
- To see how the phone stores an action: build it on the phone, let iCloud sync, copy `~/Library/Shortcuts/Shortcuts.sqlite*` to /tmp, and decode `ZSHORTCUTACTIONS.ZDATA` (binary plist) for that `ZSHORTCUT.ZNAME`.
- Icons: glyph numbers are codepoints in `/System/Library/PrivateFrameworks/VoiceShortcutClient.framework/Versions/A/Resources/WorkflowGlyphs.ttf`. Render the font to find one. TV = 59851.
