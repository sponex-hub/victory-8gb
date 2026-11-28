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

## Quick start

You need your own copy of the game (a dump folder containing `game_scarlett_master.exe`) and Rust (`rustup`).

```powershell
git clone https://github.com/sponex-hub/victory-8gb
cd victory-8gb
.\Get-NVIDIA-DLSS.cmd              # once: NVIDIA's DLSS and frame generation files, about 70 MB
cargo build --release -p victory   # a few minutes
```

Then copy the files in `launchers/` next to `game_scarlett_master.exe` (the folder layout they expect is
`<game folder>\victory-rtx-local\nvidia-source` = this repository) and start:

- `Play-Victory-FrameGen.cmd`: fast play (DLSS + frame generation).
- `Play-Victory-Cutscene.cmd`: for the opening cutscene (faces and interiors load; no DLSS or frame generation).

## Licence

GPL-3.0 (see `LICENSE`). Built on [VIctory](https://github.com/Marvisak/VIctory) and its forks; full credits in
[CREDITS.md](CREDITS.md).

**What differs here from VIctory-NVIDIA.**

- *Wording.* This repository does not name the title, so a handful of comments
  and launcher texts say "the title", one launcher script is named
  `scripts/play-framegen.ps1`, and its two optional environment names start
  with `TITLE_`.
- *Ray-tracing fixes* (in `crates/victory-gpu/src/pipeline/make.rs` and
  `memory.rs`). They only act while the title's ray tracing runs:
  - The per-material ray-tracing resolve programs are no longer waited for
    while the driver builds them, and they queue in a line of their own behind
    the pipelines that draws ask for. Before, a session with ray tracing on
    ran at about 280 ms a frame for as long as any of them was being built.
  - Memory pages made for the ray programs are no longer limited for the
    whole run (2,048 pages in VIctory-NVIDIA: they ran out within a minute
    and the ray programs read zeros from then on). They are now a budget of
    512 MB held at a time; at the budget the oldest page is given back, and a
    page that is still read is made again in the next frame. The log line
    `title memory by address: ... from faults ...` shows pages held, given
    back and wanted again.
  - A log line names the pipeline whenever a frame waited 50 ms or more for
    one.
- *The water's light on 32-lane cards.* Three changes in the shader
  translator (`crates/victory-shader/src/emit`), and the water's tiled volume
  light is switched on (`VICTORY_WATER_LIGHT=1` in the launcher's settings):
  - From VIctory-NVIDIA's newer commit `854f57f` (trustno1-coder; a port of
    Vice-Tay `c125c0c`), with its test: console lanes in groups of several
    host waves take their threads from a group counter. On NVIDIA cards some
    threads of a group ran twice and others never, which left block-shaped
    holes in the water's transmission pass.
  - A skip around a loop on a scalar test is kept for the wave to take, and a
    group's shared memory starts as the program's first store leaves it.
  - `water_shading:CS_TransmissionVolumetrics_VolumePortalsOnly` takes the
    wave-wide form (it did not translate before).
  - The water light's tile lists take a slot a lane
    (`emit/water_tile_slots.rs`, `VICTORY_WATER_TILE_SLOTS=0`: as before).
    Run as two host waves, the program that lists the water tiles to light
    let the second wave's tiles overwrite slots of the first; those tiles got
    no light and the sea had dark patches around boats, piers and lamp posts.
    The idea is xss3009's "Fix transmission tile allocation on wave32 hosts"
    (seen in the SmXme fork of VIctory-NVIDIA), written again for this tree.
    With it the open water has its colour, its light and no dark patches on
    a GeForce RTX 4070.
- *The card stays under its memory budget* (`crates/victory-gpu`: `pool.rs`,
  `resource.rs`, `shadow.rs`). Textures live in 64 MB blocks that only go
  back to the card when wholly empty, and the gate that admits new textures
  weighed the card's use minus the free part of those blocks: in long
  sessions the card went 0.8 to 1.0 GB over its budget and frames went from
  about 90 ms to about 160 ms with stalls of a second. Now a new block is
  made only if the card's real use, the block and the render targets still
  to come stay under the texture line; the sweep keeps some room free inside
  the blocks; the ray programs' arenas leave the render targets' room too. A
  texture with no room waits and shows its older view. A line
  `texture blocks: ...` says how full the blocks are and how many were not
  made. Nothing is moved or given back (`VICTORY_POOL_GATE=0`: as before).
- *Ray walkers* (`emit/lower.rs`, `emit/intersect.rs`): a load by address of a
  page that an earlier load of the same turn looked up goes through that
  look's view, and the second half of a 128-byte node through the first
  half's. A triangle step does one directory look instead of two, entering an
  instance one instead of nine. `VICTORY_MEMORY_NEAR=0` gives the old code.
- *Dynamic descriptor slots* (`crates/victory-gpu`): a list's translation
  pauses while slots are short (`VICTORY_THIN_GATE`), so draws no longer go
  without in busy scenes; one copy of a table for every length a list reads
  it to; slots go back at the start of a landing; a counter line says how
  many a frame takes and who holds them.
- *Instruments* (diagnostics builds): the card's time of draws by what was
  recorded with them and by whether they read a copy in the PC's memory, a
  census of windows of title memory, and F9 to save one frame with every
  texture its passes wrote.
- *A stall at one lock* (`crates/victory-gpu/src/host.rs`, `wait_for_slots`).
  A draw that finds no free dynamic descriptor slot used to settle everything
  in flight while holding the submission lock; the submitting thread stood at
  that lock about 13 ms a frame in busy scenes, and about 48 ms with ray
  tracing on. With `VICTORY_DYNAMIC_WAIT=1` the draw waits only for the next
  landing and does not hold the lock. It is **on** by default
  (`play --set VICTORY_DYNAMIC_WAIT=0` turns it off); the log line
  `dynamic descriptor slots: ...` shows what it did.

**Ray tracing is on by default.** Since 27 November 2026 the launcher
(`victory play`) starts the title with its own ray tracing running
(`VICTORY_BVH_BUILDER=1` in the launcher's settings), with the fixes above.
VIctory-NVIDIA has it off by default. To play without it, start with
`play --set VICTORY_BVH_BUILDER=0`: the light estimate takes its place again
and the frame rate is higher. The `raytracing` branch is the same code as
`main`.

Ray tracing is work in progress. Measured on a GeForce RTX 4070 with the
scene at 1920x1080, in one play session with the memory gate: about 12.6
frames a second at 5,000 to 7,000 draws a frame and about 10 at 7,000 to
12,000, with the card 1.3 GB under its budget throughout. The card's time is
the limit: about 30 ms a frame go to five ray-walking programs, about 40 ms
to ordinary drawing, and the water's light costs more again in sea views.
The first visit to a place is slower while the driver builds that place's
ray-tracing programs; they are saved for the next start. Known to be wrong
still: some vehicles' paint comes out a flat lime green, and while
travelling fast the ray programs' pages can lag behind.

**This fork's earlier work** (up to commit `9a9091d1`) stays in this
repository's history, with its own credits in the README of that commit.

---
