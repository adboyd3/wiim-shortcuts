# WiiM Shortcuts

One-tap iPhone shortcuts that control a WiiM amp through its local HTTP API. The first one switches the amp's input to HDMI eARC (TV), so I can put it in Control Center.

## The problem

WiiM devices have a local HTTP API (`https://<ip>/httpapi.asp?command=...`), but it is HTTPS-only with a self-signed certificate (CN=www.linkplay.com, no SAN). The "Get Contents of URL" action in iOS Shortcuts rejects it ("certificate is invalid") and has no option to skip the check. Trusting the certificate on the phone doesn't help, because the hostname never matches. The device's plain-HTTP UPnP service has no input-switch action, and the WiiM Home app adds no Shortcuts actions.

## The workaround

[a-Shell mini](https://github.com/holzschu/a-shell) (free on the App Store) adds an "Execute Command" action to Shortcuts. It runs inside an app extension, so the app stays closed, and its `curl` accepts `-k` to skip certificate checks:

```
curl -k -s -o /dev/null "https://YOUR-WIIM-NAME.local/httpapi.asp?command=setPlayerCmd:switchmode:HDMI"
```

No relay server and no always-on computer: the phone talks to the amp directly.

## Setup

1. Install **a-Shell mini** on the iPhone.
2. Open a-Shell mini and run the curl command above once, with your amp's name in place of `YOUR-WIIM-NAME`. Tap **Allow** on the Local Network prompt. If you skip this, the shortcut fails with curl exit code 7.
3. Import [dist/WiiM Source TV.shortcut](dist/WiiM%20Source%20TV.shortcut). Open it and replace `YOUR-WIIM-NAME` in the command with your amp's name.
4. Add it to Control Center: edit → Add a Control → Shortcut.

### Finding the name

The amp announces itself on the local network as `<device name>.local`, the name set in the WiiM Home app. Spaces become hyphens: "Living Room" → `Living-Room.local`. Using the name instead of the IP means the shortcut keeps working if the router assigns the amp a new IP. To check it from a Mac: `ping -c1 YOUR-WIIM-NAME.local`.

If the name doesn't resolve on your network, use the amp's IP instead (shown in the WiiM Home app or your router) and reserve that IP in the router's DHCP settings.

## Building from source

The shortcuts are plain plists in [src/](src/). `./build.sh` converts and signs them into `dist/` on macOS; `./build.sh --open` also imports them into the Shortcuts app.

The shortcut file format, the a-Shell action format, how to read shortcuts back from the Shortcuts database, and how to pick icons are covered in [docs/lessons.md](docs/lessons.md).

## Other useful commands

Replace the `command=` value:

| Action | Command |
|---|---|
| HDMI eARC | `setPlayerCmd:switchmode:HDMI` |
| Optical | `setPlayerCmd:switchmode:optical` |
| Line in | `setPlayerCmd:switchmode:line-in` |
| Bluetooth | `setPlayerCmd:switchmode:bluetooth` |
| Wi-Fi (streaming) | `setPlayerCmd:switchmode:wifi` |
| Volume 30 | `setPlayerCmd:vol:30` |
| Status | `getPlayerStatus` |

Only the HDMI command has been tested here (WiiM Amp, firmware 5.2). The others come from WiiM's HTTP API docs.
