# Serious Sam Classic: The First Encounter for Ford SYNC 3

QNX 6.5 / ARMv7 port of Serious Sam Classic TFE (Serious Engine 1.10)
for Ford SYNC 3 with gl4es, SDL2, touch and gamepad support.

Version: **1.0**

## Requirements

- FMods Tools **3.5** or newer
- **Custom Apps Loader**
- FAT32 USB stick
- Own copy of **Serious Sam Classic: The First Encounter** game files

The package does **not** include the original game data.

## Where to copy the game data

Copy the contents of your Serious Sam Classic TFE game folder into:

```
SyncMyMod/files/game_data/serioussam/
  1_00c.gro
  1_00c_Logo.gro
  1_00c_scripts.gro
  1_00_ExtraTools.gro
  1_00_music.gro
  1_04_patch.gro
  Levels/
  Controls/
  Data/
  Demos/
  Mods/
  Scripts/
  ...
```

The supported layouts are GOG/Steam (`1_00c.gro`) and the older
`SE1_10b.gro` release. At least one of `1_00c.gro` or `SE1_10b.gro` must
be present in `files/game_data/serioussam/`.

You may also copy the whole `Serious Sam Classic The First Encounter`
folder next to or inside `serioussam/`; the installer will find it.
Windows executables, saves, user profiles and logs are not required and
are skipped.

## Installation

1. Extract the ZIP.
2. Copy **`DONTINDX.MSA`** and the **`SyncMyMod`** folder to the **root** of
   the USB stick.
3. Plug the stick into the SYNC 3 unit and run the usual FMods custom app
   installation.
4. Wait for `Installation completed`.
5. Remove the USB stick and allow the unit to reboot.
6. Start **Serious Sam TFE** from the custom apps menu — it launches
   immediately (no start screen).

The mod installs to `/fs/images/fmods_apps_data/serioussam-tfe/`.
On update, existing `SaveGame/`, `Players/` and `Controls/ControlsN.ctl`
are preserved.

## Controls

The default profile already contains a gamepad layout:

- left stick — move / strafe;
- right stick — look;
- `RT` — fire, `LT` — flip weapon;
- `A` — jump, `B` — duck, `X` — use / NETRICSA, `Y` — reload;
- `LB` — walk toggle, `RB` — 3rd person view;
- `Start` — menu;
- `D-pad` — menu navigation / weapon switching; `D-pad Up` — NETRICSA.

Talk/`say:` prompt is disabled in this port (the `Talk` action was removed
from the default profile so it cannot get stuck).

Rebind buttons in game:

`OPTIONS -> PLAYERS AND CONTROLS -> CUSTOMIZE CONTROLS -> CUSTOMIZE BUTTONS`

Look sensitivity:

`OPTIONS -> PLAYERS AND CONTROLS -> CUSTOMIZE CONTROLS -> SENSITIVITY`
or `ADVANCED JOYSTICK SETUP` for per-action sensitivity/deadzone.

The profile is stored in `Controls/Controls0.ctl`.

The game runs in portable mode (`+portable`), so saves, profiles and controls
are stored inside the game directory (`SaveGame/`, `Players/`, `Controls/`).

## Input / HID

`run_serioussam.sh` calls `start_hid.sh`. If `my-hid` is not already running,
`start_hid.sh` starts it with the USB HID backend (`devh-usb.so`). If
`my-hid` is already running (for example, started with `devh-bt.so`), it is
left untouched.

## Notes

- Touch screen is supported; the touch button in the top-right corner opens
  the in-game menu.
- Audio device: `MCBSP @ 49026000 d1` (set in `run_serioussam.sh`).
- Rendering uses gl4es (`Bin/libGL.so.1`, `SE_GL4ES=1`).
- The package installs an app entry into
  `/fs/mp/fordhmi/qml/hmicustomapps/apps.json` via Custom Apps Loader.

## Package contents

```
DONTINDX.MSA
SyncMyMod/
  autoinstall.sh
  app/
    serioussam.qml
    Icon_active.png
    Icon_activepressed.png
    version.txt
    uninstall.sh
  files/
    engine/engine.tar.gz
    game_data/serioussam/        (put your game files here)
```
