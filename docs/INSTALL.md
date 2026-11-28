# Install guide (Windows 11, NVIDIA RTX)

Tested on an RTX 5060 8 GB, i7-12700KF, 32 GB RAM. Other NVIDIA RTX cards should work but are untested here.
You need **your own copy of the game** (a dump folder that contains `game_scarlett_master.exe`). This repository does
not include any game files.

## What you need

| | |
|---|---|
| Windows 11 | with the latest NVIDIA driver |
| NVIDIA RTX GPU | 8 GB or more (see "8 GB cards" below) |
| RAM | 32 GB recommended (the game uses about 19 GB) |
| Disk | the game dump, plus a few GB for caches |
| Rust | to build the program (free, step 1) |
| For frame generation | an RTX 40 or 50 card, and Windows "Hardware-accelerated GPU scheduling" on (Settings > System > Display > Graphics > Default graphics settings) |

## Step 1: install Rust (once)

1. Go to https://rustup.rs and download `rustup-init.exe`, then run it and accept the defaults.
2. If it asks for the **Visual Studio C++ Build Tools**, install them (the installer offers it): choose
   "Desktop development with C++".
3. Close and reopen any terminal afterwards.

## Step 2: get this project

Either install Git and run `git clone https://github.com/sponex-hub/victory-8gb`, or on the GitHub page click
**Code > Download ZIP** and extract it anywhere (for example `C:\victory-8gb`).

## Step 3: build the program

1. Open the folder `package` and double-click **`build.cmd`**.
2. Wait. The first build takes several minutes. When it says `Done`, a folder `package\dist` exists.

## Step 4: put it next to the game

1. Open `package\dist`, select everything inside, copy it.
2. Paste it into your **game folder**, the one that contains `game_scarlett_master.exe`.

## Step 5: DLSS and frame generation (optional but recommended)

Double-click **`Get-NVIDIA-DLSS.cmd`** in the game folder, once. It downloads NVIDIA's files (about 70 MB, or 263 MB if
the first method fails) from NVIDIA's own GitHub. Without them the game still runs, but with no DLSS or frame generation.

## Step 6: start the game

Double-click **`Play.exe`** and choose:

- **1  Play (fast).** DLSS plus frame generation (4x on RTX 50, 2x on RTX 40).
- **2  Opening cutscene.** Use this the first time, for the opening. On an 8 GB card, option 1 can draw black faces
  and interiors there. Option 2 fixes that but runs without DLSS and frame generation. After the opening, close the
  game and start option 1.

**The first start is slow** (it builds caches; it can take a long time, so do not close it). Later starts are much
faster. Your saves and caches are in `VIctory-data` next to the game.

## Controls

Mouse: look and aim. Left button: shoot. Right button: aim. Keyboard: `W A S D` move, `Space` / `Enter` = A,
`Backspace` = B, `X`, `Y`, `Q` / `E` shoulder buttons, `Esc` menu, `Tab` view, arrow keys. A controller works too.
`F3` shows the stats panel, `F1` the settings menu. On-screen prompts show controller buttons (X, A, B); that is the
game's own and cannot be changed here.

## Troubleshooting

- **Windows Defender "Threats found" on `victory.exe`.** An unsigned program that patches another program's memory can
  trigger Defender's machine-learning detection (we saw `Trojan:Win32/Bearfoos.A!ml` on a freshly built copy). The
  full source is in this repository, so you can read it and build it yourself. Whether to allow it is your decision;
  do not disable Defender as a whole.
- **`build.cmd` says cargo is not found.** Reopen the terminal after installing Rust, or reinstall it (step 1).
- **`Play.exe` says to put the files in the game folder.** `game_scarlett_master.exe` must be in the same folder as
  `Play.exe`.
- **Black faces or empty interiors in the opening.** Use option 2 (Opening cutscene).
- **Low frame rate.** About 17 to 25 frames a second are rendered on an 8 GB RTX 5060; frame generation shows 70 to 100.
  The rest is the game's own cost on this layer and is not a setting. Close Discord, browsers and the NVIDIA overlay to
  free video memory.
- **Where are my saves?** `VIctory-data\saves\...` next to the game. Copy that folder to back them up.
- **Something crashes.** Send the newest file in `VIctory-data\logs` when you ask for help.

## 8 GB cards

On 8 GB the game's textures (about 7.7 GB) do not fit the memory Windows leaves it (about 6.3 GB), so new textures
wait. Details and measurements are in [8gb-card-build.md](8gb-card-build.md).
