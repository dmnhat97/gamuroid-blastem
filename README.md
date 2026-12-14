# BlastEm for Gamuroid (Android)

The Sega Genesis / Mega Drive and Sega CD / Mega-CD core shipped in the **Gamuroid** Android app. This repository holds
the complete source of that core, including the script that builds it.

It is a copy of [libretro/blastem](https://github.com/libretro/blastem), the libretro port of
[BlastEm](https://www.retrodev.com/blastem/) by Michael Pavone. All credit for the emulator goes to him, the BlastEm
contributors and the libretro contributors. **The emulator's code is not changed**: only the files listed below were
added.

This project is not affiliated with BlastEm, libretro or Sega. Please report problems found in Gamuroid to this
repository, not to BlastEm or libretro. No game and no BIOS is included, and none can be provided.

## Which source is in which app version

Every binary we ship is built from a tag of this repository.

| Tag | Upstream commit it is based on | Used in |
| --- | --- | --- |
| `gamuroid-sega-1` | [`b910633`](https://github.com/libretro/blastem/commit/b910633a2564a167939891c1c66b8b8de0c6f22f) | Gamuroid for Android, the first version with BlastEm |

## What is different from upstream

Changed on 2026-12-14. To see the exact changes: `git diff b910633 gamuroid-sega-1`.

| File | Change |
| --- | --- |
| `gamuroid/build_android.sh` | New. Builds the binary we ship |
| `README.md`, `.gitignore` | New. The original text is still in [README](README) |

## Build

Needs the Android NDK r27 (27.0.12077973), `make` and Python 3 on macOS or Linux. It takes about five minutes.

```bash
git clone https://github.com/dmnhat97/gamuroid-blastem.git
cd gamuroid-blastem
git checkout gamuroid-sega-1
ANDROID_NDK_HOME=/path/to/ndk/27.0.12077973 bash gamuroid/build_android.sh
```

The result is `out/libblastem_libretro_android.so`: arm64-v8a, Android 7.0 (API 24) or newer, with 16 KB page alignment,
which the script checks. It is built with `Z80_DISPATCH=call NOLTO=1`, because the default needs more than 20 minutes in
the NDK's compiler for the Z80 core alone.

## Good to know

- BlastEm plays more systems than Gamuroid uses it for, which are Genesis / Mega Drive and Sega CD / Mega-CD.
- Sega CD needs your own BIOS files in the system folder: `bios_CD_U.bin`, `bios_CD_E.bin`, `bios_CD_J.bin`.
- This libretro port has no cheat support.
- Gamuroid sets `blastem_gain` to `4.5`.
- In-game saves (`.srm`, `.brm`) use the same layout and names as Genesis Plus GX. Save states of other cores cannot be
  loaded.

## License

BlastEm is free software: you can redistribute it and/or modify it under the terms of the **GNU General Public License,
version 3**, or any later version. The files added here are under the same terms. The full text is in
[COPYING](COPYING), and each source file keeps its original copyright notice. The bundled zlib, LZMA SDK and libchdr have
their own licences in their folders.

It is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

Copyright (C) Michael Pavone and the BlastEm and libretro contributors. Added files: copyright (C) 2026 dmnhat97.
