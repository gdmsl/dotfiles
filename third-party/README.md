# third-party/

Drop zone for proprietary font archives and other vendor blobs that we
can't redistribute through nixpkgs. The `.zip` / `.tar.*` / `.iso` files
in here are gitignored; only this README and `add-to-store.sh` are tracked.

The derivations in `../system/` find these archives with `requireFile`, which
looks in `/nix/store` for a file with a given name and sha256 and fails with
instructions if it's missing. So:

  - The archive can live anywhere; we just keep them here for tidiness.
  - You add it to the store **once on each machine that builds the config**,
    with `add-to-store.sh`.
  - If garbage collection removes it, run the same command again.

Store paths can't contain spaces. `add-to-store.sh` copies the archive under the
name you give it, so the download can keep its original filename.

---

## Aptos (Microsoft Office default font)

Used by `system/aptos.nix`. Every NixOS host installs it.

**Download:**

  - Sign in at <https://learn.microsoft.com/en-us/typography/font-list/aptos>
    with a Microsoft 365 account and click the download link, **or**
  - From a Windows install with M365, copy `C:\Windows\Fonts\Aptos*` and
    `C:\Program Files\Microsoft Office\root\VFS\Fonts\private\Aptos*`
    into a zip.

Save the file to this folder. The expected filename is **`Microsoft
Aptos Fonts.zip`** with sha256
`6528fd120e719a9f985e94214eca6887d1653b88456916a792a630b02e95b025`. If
yours differs, paste the new hash into `system/aptos.nix` and rebuild.

**Install into the store:**

```bash
third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
sudo nixos-rebuild switch --flake .#yara
```

---

## Adding more proprietary fonts (Segoe UI etc.)

The same pattern works for any other font Microsoft (or anyone else)
won't let nixpkgs redistribute. The recipe:

1. **Get the archive.** For Segoe UI, the only legal source is your own
   Windows install — copy `C:\Windows\Fonts\segoe*.ttf` into a zip.
2. **Drop it in this folder** with a descriptive name, e.g.
   `Segoe-UI-Fonts.zip`.
3. **Compute the hash:** `sha256sum third-party/Segoe-UI-Fonts.zip`.
4. **Write a derivation** under `system/` modeled on `aptos.nix`. Fill
   in `name`, `sha256`, and the install phase (most font zips are flat
   `.ttf` files; the existing `install -Dm644 -t .../truetype *.ttf`
   line is usually all you need).
5. **Wire it in** by adding `(pkgs.callPackage ./<your-font>.nix { })`
   to `fonts.packages` in `system/default.nix`. Add the package's
   `pname` to the unfree allowlist in `system/nixpkgs-config.nix` if you
   marked it `licenses.unfree`.
6. **One-time store add:**
   ```bash
   third-party/add-to-store.sh third-party/Segoe-UI-Fonts.zip segoe-ui-fonts.zip
   ```
7. **Rebuild.**

### Pointers for common Microsoft fonts

| Font family | Where to find it |
|---|---|
| Segoe UI / Segoe UI Variable | `C:\Windows\Fonts\segoe*` on any Windows 10/11 install |
| Segoe MDL2 / Fluent Icons | `C:\Windows\Fonts\Seg*Icons.ttf` (Win 10+ / Win 11) |
| Sitka, Bahnschrift, Gabriola | `C:\Windows\Fonts\` (ship with Win 10+) |
| Marlett | `C:\Windows\Fonts\marlett.ttf` |
| Office 2007 ClearType (Calibri etc.) | already covered by `vista-fonts` in nixpkgs |
| Web core fonts (Arial, Times…) | already covered by `corefonts` in nixpkgs |
| Cascadia Code | already covered by `cascadia-code` in nixpkgs |
| Selawik (open Segoe UI clone) | not in nixpkgs and not shipped as binaries; build from <https://github.com/microsoft/Selawik> with `fontmake` and drop the .ttfs here |

Open-source Microsoft fonts are often in nixpkgs already: check
`nix search nixpkgs <name>` before going down the `requireFile` path.
