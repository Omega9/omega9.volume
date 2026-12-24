# Volume

A fork of YASB's Volume widget: master volume and per-app volumes, with square corners (`radius: 0`) and centered content.

```
yasbc addons install https://github.com/Omega9/omega9.volume
```

All options live in `Volume.qml`.

## Install all omega9 addons at once

`install-all.ps1` installs all 17 `omega9.*` addons from GitHub using `yasbc`. Addon folders that already exist are skipped, so no files are overwritten, and `config.yaml` is not changed.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-all.ps1
```

Or run it directly from GitHub:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Omega9/omega9.volume/main/install-all.ps1 | iex"
```

To remove all `omega9.*` addons later, run `uninstall-all.ps1`; their folders are moved to the Recycle Bin and `config.yaml` is not changed:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall-all.ps1
```
