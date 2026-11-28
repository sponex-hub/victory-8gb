# Series S + DLSS Quality + frame generation (4x on RTX 50), with the tuning found in this session.
# TITLE_FRAMEGEN_X=2..6 overrides the 4x. Needs NVIDIA files in victory-rtx-local\nvidia-source\nvidia-sdk.
#
# Default (Play-Victory-FrameGen.cmd): fast play. Textures stay inside the card's memory budget, so in the opening
# cutscene some faces and interiors can draw black (the 8 GB card cannot hold them all).
# -Cutscene (Play-Victory-Cutscene.cmd): textures may go over the budget (Windows keeps the coldest in system memory),
# so the opening cutscene draws its faces and interiors. DLSS and frame generation are OFF there: with the over-commit
# on, DLSS reports "out of VRAM" and skips almost every frame (3,000+ in 6 minutes), and busy scenes run about 30%
# slower. Use it to watch the opening, then play with the default launcher.
param([switch]$Cutscene, [switch]$NativeKbm, [int]$Room = 0)
$gameDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceDir = Join-Path $gameDir 'victory-rtx-local\nvidia-source'
$env:VICTORY_CONFIG = ''
$env:VICTORY_GAME_DIR = $gameDir
$env:VICTORY_CACHE_DIR = Join-Path $gameDir 'victory-rtx-local\nvidia-cache'
$env:VICTORY_DATA_DIR = Join-Path $gameDir 'victory-rtx-local\nvidia-data'
$renderLog = Join-Path $sourceDir ('test-logs\{0}-{1:yyyyMMdd-HHmmss}.log' -f $(if ($Cutscene) { 'cutscene' } else { 'framegen' }), (Get-Date))
Write-Host "Live render and FPS log: $renderLog"

$cpus = [Environment]::ProcessorCount
$x = if ($env:TITLE_FRAMEGEN_X -match '^[2-6]$') { [int]$env:TITLE_FRAMEGEN_X } else { 4 }
$more = @{
    VICTORY_BVH_BUILDER = '0'
    VICTORY_LOG = 'info'
    VICTORY_LOG_FILE = $renderLog
    VICTORY_PANEL = '1'
    VICTORY_FPS_LINE = '1'
    VICTORY_PIPELINE_WAIT_MS = '50'
    VICTORY_LIBRARY_STATIC_SAMPLERS = '1'
    # The fork's worker-pool sizes for 16+ logical CPUs (play-framegen.ps1), which Play-Victory-Logged.ps1 never set.
    VICTORY_PLACED_ORDER = '1'
    # Runs the water's tiled light (left out otherwise: water is darker and bluer). Costs about 15 ms of GPU a frame.
    # If dark blocks show in the sea, remove this line.
    VICTORY_WATER_LIGHT = '1'
    # Indirect light estimate (the game's ray-traced bounce light is off). 0.8 and 1.5 left cutscene faces and rooms in black
    # shadow; 3 lit them in frame captures without blowing out (8 did). Lower it if outdoor scenes look washed out.
    VICTORY_AMBIENT = '3'
    # Mouse and keyboard: the mouse drives the right stick (look/aim), left button = shoot, right button = aim
    # (WASD move, Space = A, Q/E shoulders, Enter, Esc, arrows). WARP re-centres the cursor so aiming never stops at
    # the screen edge. VICTORY_MOUSE_SENS=0.5..2 changes the speed; VICTORY_MOUSE_PAD=0 turns the mouse off.
    VICTORY_MOUSE_WARP = '1'
}
if ($cpus -ge 16) { $more.VICTORY_THIN_THREADS = '12'; $more.VICTORY_UNDER_THREADS = '8'; $more.VICTORY_LAND_THREADS = '6' }
if ($Room -gt 0) { $more.VICTORY_TEXTURE_ROOM_PERCENT = [string]$Room }   # test: texture room line, % of budget
# -NativeKbm (experiment): no stand-in gamepad; the game sees the real keyboard and mouse (key prompts?). Unplug pads.
if ($NativeKbm) { $more.VICTORY_ONE_PAD = '0'; $more.VICTORY_NO_STANDIN = '1' }
if ($Cutscene) {
    # 125% of the budget: the textures' whole working set (about 7.7 GB against a budget of about 6.3 GB) fits.
    $more.VICTORY_TEXTURE_ROOM_PERCENT = '125'
    # With room, textures upload sooner and could be read while the title is still writing them (rainbow-noise faces):
    # wait for the title's memory to hold still before reading.
    $more.VICTORY_TEXTURE_NO_WAIT = '0'
    $opts = @{ Dlss = 'off'; NoFrameGenReady = $true }
} else {
    $opts = @{ Dlss = 'quality'; FrameGen = $true; FrameGenX = $x }
}
& (Join-Path $sourceDir 'scripts\play-local-test.ps1') `
    -Exe (Join-Path $gameDir 'game_scarlett_master.exe') `
    -Build release -SeriesS @opts -More $more
