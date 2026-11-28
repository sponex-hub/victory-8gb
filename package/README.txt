VIctory 8GB build: how to start the game

1. Build the package (needs Rust, https://rustup.rs): double-click build.cmd.   -> package\dist\
2. Copy everything in dist\ next to game_scarlett_master.exe (your own dump of the game).
3. Double-click Get-NVIDIA-DLSS.cmd once (NVIDIA's DLSS and frame generation files, about 70 MB; optional).
4. Double-click Play.exe and choose:
     1  Play (fast)           DLSS + frame generation when the NVIDIA files are there
     2  Opening cutscene      faces and interiors load; no DLSS or frame generation
   Mouse: look/aim, left button shoot, right button aim. Keys: WASD, Space, Q/E, Enter, Esc, arrows. F3 = stats panel.

The first start is slow: it builds caches (about 25 minutes of translation, then a few minutes of pipelines).
Saves and caches are in VIctory-data\ next to the game.

Windows Defender: an unsigned program that patches another program's memory can be flagged by its machine-learning
detection (we saw "Trojan:Win32/Bearfoos.A!ml" on a freshly built victory.exe on one PC). The source is all in this
repository; that is why a prebuilt exe is not published. Building it yourself and judging for yourself is the safe way.
