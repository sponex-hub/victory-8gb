param([switch]$GpuTiming)
$ErrorActionPreference = 'Continue'
$gameDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceDir = Join-Path $gameDir 'victory-rtx-local\nvidia-source'
$env:VICTORY_CONFIG = ''
$env:VICTORY_GAME_DIR = $gameDir
$env:VICTORY_CACHE_DIR = Join-Path $gameDir 'victory-rtx-local\nvidia-cache'
$normalData = Join-Path $gameDir 'victory-rtx-local\nvidia-data'
$env:VICTORY_DATA_DIR = if ($GpuTiming) { Join-Path $gameDir 'victory-rtx-local\diagnostics-data' } else { $normalData }
if ($GpuTiming -and -not (Test-Path -LiteralPath $env:VICTORY_DATA_DIR)) {
    Copy-Item -LiteralPath $normalData -Destination $env:VICTORY_DATA_DIR -Recurse
}
$renderLog = Join-Path $sourceDir (('test-logs\{0}-{1:yyyyMMdd-HHmmss}.log' -f $(if ($GpuTiming) { 'gpu-timing' } else { 'render' }), (Get-Date)))
Write-Host "Live render and FPS log: $renderLog"

$more = @{
    VICTORY_BVH_BUILDER = '0'
    VICTORY_LOG = 'info'
    VICTORY_LOG_FILE = $renderLog
    VICTORY_PANEL = '1'
    VICTORY_FPS_LINE = '1'
    # ~1,700 pipelines are compiled at every start (5-7 min). Waiting up to 500 ms a frame for them mostly times out
    # and drops the draw anyway (277 ms frames); 50 ms keeps the game moving while they finish.
    VICTORY_PIPELINE_WAIT_MS = '50'
    # TEST: keep static-sampler pipelines in the library so later starts skip the compile. Risk: wrong colour-grading
    # filtering (posterized light, green/magenta fringes). Remove this line to go back.
    VICTORY_LIBRARY_STATIC_SAMPLERS = '1'
}
if ($GpuTiming) {
    $more.VICTORY_GPU_TIMING = '1'
    $more.VICTORY_D3D12_DRED = '1'
    $more.VICTORY_RELAY = '0'
    $more.VICTORY_LATE_WAIT = '0'
}
& (Join-Path $sourceDir 'scripts\play-local-test.ps1') `
    -Exe (Join-Path $gameDir 'game_scarlett_master.exe') `
    -Build $(if ($GpuTiming) { 'diag' } else { 'release' }) `
    -SeriesS -Dlss off -NoFrameGenReady -More $more
