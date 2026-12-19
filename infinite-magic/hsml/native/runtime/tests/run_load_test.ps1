# Builds and runs the Linux load test (tests/load_test.c) against this root's built .so (out/<id>/<variant>/<so>; run build.ps1 -Only <id> first).
# One line per check; exits non-zero on any failure. Linux only (gcc, the .so file). The same file in every root: the mod is the one whose
# generated site table sits in gen/, its parameters are in $mods below.
param([string]$ExtraDefine = '')   # -ExtraDefine: a gcc flag added to the host build (the red check uses -DEXPECT_HOOKS=4)
$ErrorActionPreference = 'Stop'
$rt = Split-Path -Parent $PSScriptRoot
# per mod: its .so, the one hook's guest address, and (a call-site site, entry hook on Linux) the return address its detour filters on
$mods = @{
    'infmagic' = @{ so = 'InfiniteMagic.so';    guest = '0x804bd8c0ULL'; ret = '' }
    'radiance' = @{ so = 'FullMagicRadiance.so'; guest = '0x802f2b70ULL'; ret = '0x802efe80ULL' }
}
$work = Join-Path ([IO.Path]::GetTempPath()) ("hhs-load-test-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
$bad = 0
function Run([string]$exe, [string[]]$a) {
    $lines = & $exe @a 2>&1
    $code = $LASTEXITCODE
    $lines | ForEach-Object { Write-Output "$_" }
    if ($code -ne 0) { $script:bad++ }
}
try {
    if (-not (Get-Command gcc -ErrorAction SilentlyContinue)) { throw "gcc not found: install it (Debian/Ubuntu: apt install gcc)" }
    $tables = @(Get-ChildItem -LiteralPath (Join-Path $rt 'gen') -Filter '*_sites.c')
    if ($tables.Count -ne 1) { throw "expected exactly one gen/*_sites.c, found $($tables.Count)" }
    $tbl = $tables[0]
    if ($tbl.Name -notmatch '^(?<id>[a-z]+)_(?<v>[a-z0-9-]+)_sites\.c$') { throw "unexpected site table name $($tbl.Name)" }
    $id = $Matches.id; $v = $Matches.v
    $p = $mods[$id]
    if (-not $p) { throw "no load test parameters for mod $id (tests/run_load_test.ps1)" }
    $so = Join-Path $rt "out/$id/$v/$($p.so)"
    if (-not (Test-Path -LiteralPath $so)) { throw "$so is missing: run build.ps1 -Only $id first" }
    $flags = @('-O1', '-std=gnu11', '-Wall', '-Wno-unused-function', '-DZSTD_DISABLE_ASM', '-DHHS_RUNTIME=1', '-rdynamic', '-I', (Join-Path $rt 'include'), '-I', (Join-Path $rt 'third_party'),
               "-DEXPECT_GUEST=$($p.guest)") + $(if ($p.ret) { @("-DDETOUR_RET=$($p.ret)") } else { @() }) + @($ExtraDefine | Where-Object { $_ })
    $lib = Join-Path $work 'lib'; New-Item -ItemType Directory -Path $lib | Out-Null
    $exe = Join-Path $work "load_test_$id"
    & gcc @flags (Join-Path $rt 'tests/load_test.c') $tbl.FullName -o $exe -ldl
    if ($LASTEXITCODE) { throw "load test host build failed ($id)" }
    Run $exe @($v, $so)
    # The shared-memory adapter, and the call-site refusal (a stand-in mod whose only hook is HHS_RT_CALLSITES)
    Run $exe @('--shm', $so)
    $cs = Join-Path $lib 'callsite_mod.so'
    & gcc @flags -fPIC -shared -fvisibility=hidden -DCALLSITE_MOD (Join-Path $rt 'tests/load_test.c') (Join-Path $rt 'hhs_rt.c') -o $cs
    if ($LASTEXITCODE) { throw "call-site stand-in build failed" }
    Run $exe @('--callsite', $cs)
    # A call-site site's Linux form: the generated detour, driven directly
    if ($p.ret) { Run $exe @('--detour') }
} finally {
    if ((Test-Path -LiteralPath $work) -and $work.Contains('hhs-load-test-')) { Remove-Item -LiteralPath $work -Recurse -Force }
}
if ($bad) { Write-Output "load test: FAILED ($bad run(s) with failures)"; exit 1 }
Write-Output "load test: all checks passed"
