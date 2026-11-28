# VIctory 8GB build

A build of VIctory for **8 GB NVIDIA cards** (tested on an RTX 5060 8 GB). What it adds:

- **Opening-cutscene fix.** On an 8 GB card the title's textures do not fit inside the memory Windows gives the
  game, so faces and interiors in the opening cutscene drew black. A texture limit above the card's budget
  (`VICTORY_TEXTURE_ROOM_PERCENT`, now up to 200) lets them load. See [docs/8gb-card-build.md](docs/8gb-card-build.md).
- **Mouse and keyboard play.** The mouse drives look and aim, left button shoots, right button aims.
- **Launchers** (`launchers/`): fast play with DLSS and 4x frame generation, a cutscene launcher, and a logged one.
- **About 1 minute of start-up compiling instead of 5-7**, and the water light, light estimate and thread tuning
  switched on.

Known problems and measured numbers are in [docs/8gb-card-build.md](docs/8gb-card-build.md). Reference notes from the projects this is built on (every `VICTORY_*` switch, background): [docs/upstream-README.md](docs/upstream-README.md).

## What it looks like

**Opening cutscene, before and after the fix** (left: normal settings on an 8 GB card, the faces' textures are still
waiting for memory; right: the cutscene launcher):

![Before and after: police station and baby](docs/screenshots/police-station-and-baby.jpg)

**Water** with the water light fix on:

![Water](docs/screenshots/water.jpg)

Screenshots are the game's own output at the Series S profile (1280x720 internal), saved from this build. Frame
generation shows about 70-100 fps on screen from about 17-25 rendered; see [docs/8gb-card-build.md](docs/8gb-card-build.md).

**New here? Read the [install guide](docs/INSTALL.md)** (step by step, with troubleshooting).

## Quick start

You need your own copy of the game (a dump folder containing `game_scarlett_master.exe`) and Rust (`rustup`).

```powershell
git clone https://github.com/sponex-hub/victory-8gb
cd victory-8gb
.\Get-NVIDIA-DLSS.cmd              # once: NVIDIA's DLSS and frame generation files, about 70 MB
cargo build --release -p victory   # a few minutes
```

**Easiest:** open `package/` and double-click `build.cmd` (it builds everything), then follow `package/README.txt`: copy `dist\` next to the game and double-click `Play.exe`.

Or the manual way: copy the files in `launchers/` next to `game_scarlett_master.exe` (the folder layout they expect is
`<game folder>\victory-rtx-local\nvidia-source` = this repository) and start:

- `Play-Victory-FrameGen.cmd`: fast play (DLSS + frame generation).
- `Play-Victory-Cutscene.cmd`: for the opening cutscene (faces and interiors load; no DLSS or frame generation).

## Licence

GPL-3.0 (see `LICENSE`). Built on [VIctory](https://github.com/Marvisak/VIctory) and its forks; full credits in
[CREDITS.md](CREDITS.md).
