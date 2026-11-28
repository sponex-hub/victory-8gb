# 8 GB card build: what changed and why

Built on top of this fork (see README.md and the repository history for the credits: VIctory, VIctory-NVIDIA,
foxhound and the others named there; GPL-3.0-or-later). Tested on an RTX 5060 8 GB, i7-12700KF, Windows 11.
This repository holds source only: no game files and none of NVIDIA's DLSS files (run `Get-NVIDIA-DLSS.cmd`).

## The finding

On an 8 GB card the title's textures do not fit. Windows leaves the game about 6.3 GB (the desktop and other apps hold
about 1.6 GB); the game wants about 7.7 GB (5.5 GB of textures, 1.9 GB of render targets, buffers). The log line
`the texture queue's room: ... no room, new textures wait` shows it from about 40 s after launch, so faces and
interiors in the opening cutscene draw black (their textures wait). It is the same with frame generation off.
Upload speed, the 16 ms texture budget, DLSS Performance (render targets stay about 2 GB) and the idle sweep do not
help. A texture limit above the card's budget does, at a price.

## Source changes

- `crates/victory-gpu/src/resource.rs`: `VICTORY_TEXTURE_ROOM_PERCENT` was clamped to 97. It now goes to 200, so the
  textures can pass the budget (Windows keeps the coldest in system memory). 125 fits an 8 GB card. Costs: busy scenes
  about 30% slower, and **DLSS reports "out of VRAM" and skips almost every frame** while over budget, so use it with
  DLSS and frame generation off (the cutscene launcher does).
- `crates/victory-hle/src/modules/gameinput.rs`: mouse and keyboard play. The title reads one virtual pad, so the mouse
  never reached it. The mouse now drives the right stick (look/aim), left button = right trigger (shoot), right button
  = left trigger (aim); Space = A. `VICTORY_MOUSE_SENS` scales it, `VICTORY_MOUSE_PAD=0` turns it off, set
  `VICTORY_MOUSE_WARP=1` so aiming does not stop at the screen edge. `VICTORY_NO_STANDIN=1` with `VICTORY_ONE_PAD=0`
  removes the stand-in pad (experiment; the title still draws pad button icons).

## Launchers (`launchers/`, put them beside `game_scarlett_master.exe`)

- `Play-Victory-FrameGen.cmd`: fast play. Series S profile, DLSS Quality, 4x frame generation (RTX 50), stored pipeline
  library (start-up compile of about 1,700 pipelines drops from 5-7 min to about 1 min; this overrides a safeguard,
  see `VICTORY_LIBRARY_STATIC_SAMPLERS` in `pipeline/library.rs`), water light on, light estimate 3, mouse on.
- `Play-Victory-Cutscene.cmd`: for the opening cutscene. DLSS and frame generation off, texture limit 125%.
- `Play-Victory-Logged.cmd`: no frame generation, with the F3 panel and logs.

## Known problems

Faces can still load late, half-loaded or as noise in the first minute (textures uploaded while the title is still
writing them are not refreshed again). The title's own ray tracing crashes on the Series S profile here. Rendered
frame rate is about 17-25 fps (CPU copy path and GPU both near 45-50 ms); frame generation shows 70-100.
Tuning notes for each switch are in the comments where it is read.
