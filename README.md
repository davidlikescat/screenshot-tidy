# ScreenshotTidy

A tiny background macOS agent that keeps your Desktop clean by automatically moving screenshots and screen recordings into dated folders. No menu bar icon, no Dock icon — it just runs quietly and gets out of the way.

I built it as a lighter replacement for menu-bar screenshot organizers that take up a slot in your menu bar. This one doesn't.

## What it does

- Watches `~/Desktop` every few seconds
- Moves screenshots (`Screenshot / Screen Shot / 스크린샷 *.png`) → `~/Desktop/YYYY/MM/`
- Moves screen recordings (`*.mov`, `*.mp4`) → `~/Desktop/recordings/YYYY/MM/`
- Dates come from the filename (`YYYY-MM-DD`), falling back to the file's creation date
- Logs to `~/Library/Logs/screenshot-tidy.log`

## Design

- No `NSStatusItem` (no menu bar icon) and no Dock icon (`.accessory` / `LSUIElement`)
- Safe by default: only strict filename patterns, only top-level Desktop files, and only files that have been stable for a couple of seconds
- Single Swift file (AppKit), compiled with `swiftc`

## Build

```bash
./build.sh    # builds to ~/Applications/ScreenshotTidy.app
```

On first run macOS will ask for permission to access your Desktop folder — allow it (TCC), or nothing moves.

To stop: `pkill -x ScreenshotTidy`. To run at login, add the app to Login Items.

## License

MIT — see [LICENSE](LICENSE).
