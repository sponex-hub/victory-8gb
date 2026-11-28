# VIctory 8GB build: starts the game. Put this file, victory.exe and Play.exe next to game_scarlett_master.exe.
#   Play.ps1            fast play (DLSS + frame generation if NVIDIA's files are there)
#   Play.ps1 -Cutscene  for the opening cutscene (faces/interiors load; no DLSS or frame generation)
param([switch]$Cutscene)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$exe = Join-Path $root 'game_scarlett_master.exe'
$victory = Join-Path $root 'victory.exe'
if (-not (Test-Path $exe)) { Write-Host "game_scarlett_master.exe is not in $root. Put these files in your game folder."; exit 1 }
if (-not (Test-Path $victory)) { Write-Host "victory.exe is not in $root."; exit 1 }
$data = Join-Path $root 'VIctory-data'
New-Item -ItemType Directory -Force (Join-Path $data 'cache'), (Join-Path $data 'saves'), (Join-Path $data 'logs') | Out-Null
# Switches left over in this window are cleared.
Get-ChildItem Env:VICTORY_* -ErrorAction SilentlyContinue | ForEach-Object { Remove-Item "Env:$($_.Name)" }
$env:VICTORY_CONFIG = ''
$env:VICTORY_GAME_DIR = $root
$env:VICTORY_CACHE_DIR = Join-Path $data 'cache'
$env:VICTORY_DATA_DIR = Join-Path $data 'saves'
$settings = @{
    # Submission and copy machinery
    VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY = '2'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'
    VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_AWAKE = '1'
    VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'
    VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'
    # Shader writes into big write-combined copies stay on the card (-5 ms a frame)
    VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'
    # The title's page-mapping copies kept without Windows views (no cutscene freezes at scene cuts)
    VICTORY_SOFT_VIEWS = 'copies'
    # Textures: pool with no blocks made ahead, 16 ms a pass, no catch-up, levels not on demand (sharp)
    VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'
    VICTORY_TEXTURE_STAGE_MS = '16'; VICTORY_LEVELS_ON_DEMAND = '0'
    VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '0'; VICTORY_TABLED_REREAD = '1'
    VICTORY_QUEUE_HOST_TEXTURES = '0'
    # Descriptor heaps' records
    VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'
    VICTORY_HEAP_SYNC_AT_SUBMIT = '1'
    # Light without the title's ray tracing: an estimate of indirect light and of reflections
    VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_AMBIENT_SPECULAR = '1'
    # Pixel programs keep the console's early depth test
    VICTORY_EARLY_DEPTH = '1'
    # Left out: the decal heap's defragmentation (5.6 ms of GPU a frame) and the heat-haze pass (smeared blocks)
    VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'
    # Pipelines the title makes are written down, so `victory warm` can make them ahead
    VICTORY_PIPELINE_BOOK = '1'
}

# Series S profile, no frame cap, F3 stats panel
$settings.VICTORY_FRAME_INTERVAL_US = '1000'
$settings.VICTORY_PANEL = '1'
$settings.VICTORY_FPS_LINE = '1'
$settings.VICTORY_BVH_BUILDER = '0'
# Found on an 8 GB RTX 5060: see docs/8gb-card-build.md in the repository
$settings.VICTORY_PIPELINE_WAIT_MS = '50'
$settings.VICTORY_LIBRARY_STATIC_SAMPLERS = '1'
$settings.VICTORY_PLACED_ORDER = '1'
$settings.VICTORY_WATER_LIGHT = '1'
$settings.VICTORY_AMBIENT = '3'
$settings.VICTORY_MOUSE_WARP = '1'
$cpus = [Environment]::ProcessorCount
if ($cpus -ge 16) { $settings.VICTORY_THIN_THREADS = '12'; $settings.VICTORY_UNDER_THREADS = '8'; $settings.VICTORY_LAND_THREADS = '6' }
$gpu = (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'NVIDIA' } | Select-Object -First 1).Name
$sl = Join-Path $root 'nvidia-sdk\Streamline\bin\x64'
if ($Cutscene) {
    # Textures may go over the card's memory budget (Windows keeps the coldest in system memory): the opening
    # cutscene's faces and interiors load. DLSS skips frames while over budget, so it stays off here.
    $settings.VICTORY_TEXTURE_ROOM_PERCENT = '125'
    $settings.VICTORY_TEXTURE_NO_WAIT = '0'
    Write-Host 'Cutscene mode: no DLSS or frame generation.'
} elseif (Test-Path (Join-Path $sl 'sl.interposer.dll')) {
    $x = if ($gpu -match 'RTX\s*50\d\d') { 4 } elseif ($gpu -match 'RTX\s*40\d\d') { 2 } else { 0 }
    $settings.VICTORY_DLSS = '1'; $settings.VICTORY_DLSS_MODE = 'quality'; $settings.VICTORY_STREAMLINE_DIR = $sl
    if ($x -gt 0) { $settings.VICTORY_FRAMEGEN = '1'; $settings.VICTORY_FRAMEGEN_X = [string]$x; $settings.VICTORY_TEXTURE_ROOM_PERCENT = '80' }
    Write-Host "DLSS on, frame generation ${x}x (GPU: $gpu)."
} else {
    Write-Host 'NVIDIA DLSS files not found: running without DLSS and frame generation. Run Get-NVIDIA-DLSS.cmd once to get them.'
}
foreach ($k in $settings.Keys) { Set-Item "Env:$k" $settings[$k] }
$log = Join-Path $data ('logs\play-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date))
$env:VICTORY_LOG = 'info'; $env:VICTORY_LOG_FILE = $log
Write-Host "Starting. The first start is slow (it builds caches). F3 shows the stats panel. Log: $log"
Set-Location $root
& $victory run $exe --console series-s --execute
