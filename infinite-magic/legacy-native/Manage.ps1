# Standalone source installer. Never updates Hyrule HUD Suite Manager.
# Installation creates a private tools copy beneath the selected game folder;
# original tools, mod sources, executables and saves are untouched until the
# user explicitly requests a rebuild. Requires Windows PowerShell 5.1.
param([ValidateSet('Install','Uninstall','Rebuild','Check')][string]$Action='Install',
      [string]$Game='', [string]$Tools='', [string]$Python='')
$ErrorActionPreference='Stop'
function FileHash([string]$path) {
    $s=[IO.File]::OpenRead($path);$h=[Security.Cryptography.SHA256]::Create()
    try{return (-join($h.ComputeHash($s)|ForEach-Object{$_.ToString('x2')}))}finally{$s.Dispose();$h.Dispose()}
}
$Package=$PSScriptRoot
$manifest=Get-Content -LiteralPath (Join-Path $Package 'mod.json') -Raw | ConvertFrom-Json
if ($manifest.family -notin @('infinite-magic','magic-radiance')) { throw 'Unknown standalone magic package.' }
$ownHost=if($manifest.family -eq 'infinite-magic'){'host/pmagic_infinite_magic.c'}else{'host/pmagic_magic_radiance.c'}
$own=@($ownHost,('nx2/pmagic_sites/'+$manifest.family+'.json'))
$shared=@('host/pmagic.h','host/pmagic_core.c','nx2/pmagic_patches.py')
if(@(Compare-Object @($manifest.files | Sort-Object) @($own | Sort-Object)).Count -or
   @(Compare-Object @($manifest.shared | Sort-Object) @($shared | Sort-Object)).Count) { throw 'Package declares unexpected destination files.' }
foreach($rel in $own+$shared) {
    $p=Join-Path $Package ('sources/'+$rel)
    if(-not(Test-Path -LiteralPath $p) -or (FileHash $p) -ne [string]$manifest.source_hashes.$rel) { throw "Package source hash failed: $rel" }
}
function Full([string]$p) { return [IO.Path]::GetFullPath($p).TrimEnd('\') }
function Under([string]$path,[string]$root) {
    return (Full $path).StartsWith((Full $root)+'\',[StringComparison]::OrdinalIgnoreCase)
}
function NoLinks([string]$path) {
    $p=Full $path
    while($p) {
        if(Test-Path -LiteralPath $p) {
            if((Get-Item -Force -LiteralPath $p).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Linked path is not supported: $p" }
        }
        $parent=Split-Path -Parent $p;if($parent -eq $p){break};$p=$parent
    }
}
function Put([string]$path,[string]$text) {
    NoLinks $path
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $path) | Out-Null
    [IO.File]::WriteAllText($path,$text,[Text.UTF8Encoding]::new($false))
}
function SafeRemove([string]$path,[string]$root) {
    if(-not(Under $path $root)){throw "Refused removal outside private workspace: $path"}
    NoLinks $path
    if(Test-Path -LiteralPath $path){Remove-Item -LiteralPath $path -Force}
}
if(-not $Game) { $Game=(Read-Host 'Game folder (contains romfs and the native game executable)').Trim('"') }
$Game=Full $Game;NoLinks $Game
if([IO.Path]::GetExtension($Game) -ieq '.exe') {
    if([IO.Path]::GetFileName($Game) -notin @('hookshot.exe','longshot.exe')){throw 'Choose the game executable, not its Builder.'}
    $Game=Split-Path -Parent $Game
    if((Split-Path -Leaf $Game) -eq 'bin'){$Game=Split-Path -Parent $Game}
}
if(-not(Test-Path -LiteralPath (Join-Path $Game 'romfs') -PathType Container)){throw 'Choose an existing native game folder with romfs.'}
$recordPath=Join-Path $Game '.hookshot_build.json'
$record=if(Test-Path -LiteralPath $recordPath){Get-Content -LiteralPath $recordPath -Raw | ConvertFrom-Json}else{$null}
$platform=if($record){'hookshot'}else{'longshot'}
$magicHome=Join-Path $Game '.personal-magic'
$private=Join-Path $magicHome 'tools'
$stateFile=Join-Path $magicHome 'workspace.json'
$state=if(Test-Path -LiteralPath $stateFile){Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json}else{$null}
NoLinks $magicHome
if($Action -ne 'Check' -and (Get-Process -Name longshot,hookshot,LongshotBuilder,HookshotBuilder -ErrorAction SilentlyContinue)) { throw 'Close the native game and builder before this action.' }
if($Action -eq 'Check') {
    Write-Host "Package: $($manifest.name) | platform: $platform | game: $Game"
    Write-Host ('Private tools present: '+[bool]$state)
    if($record){Write-Host ('Current recorded tools: '+$record.tools)}
    exit 0
}
if(-not $state) {
    if($Action -ne 'Install'){throw 'No standalone magic workspace exists for this game.'}
    if(-not $Tools -and $record){$Tools=[string]$record.tools}
    if(-not $Python -and $record){$Python=[string]$record.python}
    if(-not $Tools){$Tools=(Read-Host 'Current build tools folder (contains nx2 and host; use the tools that built your current HUD Suite game)').Trim('"')}
    $Tools=Full $Tools;NoLinks $Tools
    if(-not(Test-Path -LiteralPath (Join-Path $Tools 'nx2\make_game.py'))){throw 'Build tools were not found.'}
    if(Under $magicHome $Tools){throw 'Game workspace must be outside the selected tools.'}
    if(Test-Path -LiteralPath $private){throw 'An incomplete private workspace exists. Keep it for diagnosis; choose a fresh test copy of the game.'}
    if(-not $Python){$Python=Join-Path $Tools 'python\python.exe'}
    if(-not(Test-Path -LiteralPath $Python)){$Python=(Read-Host 'Python executable from your native builder').Trim('"')}
    if(-not(Test-Path -LiteralPath $Python)){throw 'Builder Python was not found.'}
    Write-Host 'Copying current build tools privately for this game (may require several GB)...'
    New-Item -ItemType Directory -Force -Path $magicHome | Out-Null
    # A failed copy leaves diagnosis evidence; no recursive cleanup/deletion.
    Copy-Item -LiteralPath $Tools -Destination $private -Recurse
    $setup=Join-Path (Split-Path -Parent $Tools) 'HookshotBuilder-Setup.exe'
    if(Test-Path -LiteralPath $setup){Copy-Item -LiteralPath $setup -Destination (Join-Path $magicHome 'HookshotBuilder-Setup.exe')}
    $state=@{tools=$Tools;python=(Full $Python);platform=$platform;game=$Game;original_hookshot_record=$record}
    Put $stateFile ($state | ConvertTo-Json -Depth 15)
}
if($state.platform -ne $platform -or (Full $state.game) -ne $Game){throw 'Workspace target identity does not match this game.'}
$op=Join-Path $private 'nx2\oot_patches.py'
$text=[IO.File]::ReadAllText($op)
$begin='# >>> Personal Magic Mods'
$end='# <<< Personal Magic Mods'
$block="`n$begin`nimport pmagic_patches as _personal_magic`npatch_file, report = _personal_magic.wrap(patch_file, report)`n$end`n"
if($Action -eq 'Install') {
    if($text -notmatch '(?m)^def patch_file\(.*protect_hearts=False' -or $text -notmatch '(?m)^def report\('){throw 'Unsupported build patch interface; no installation applied.'}
    $backup=Join-Path $magicHome ('backup-'+(Get-Date -Format yyyyMMdd-HHmmss)+'-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    New-Item -ItemType Directory -Path $backup | Out-Null
    Copy-Item -LiteralPath $op -Destination (Join-Path $backup 'oot_patches.py')
    foreach($rel in @($manifest.shared)+@($manifest.files)) {
        if($rel -notmatch '^(host/pmagic[^/]*\.(c|h)|nx2/pmagic_patches\.py|nx2/pmagic_sites/(infinite-magic|magic-radiance)\.json)$'){throw "Unrecognized payload: $rel"}
        $source=Join-Path $Package ('sources/'+$rel);$dest=Join-Path $private $rel
        if(-not(Under $dest $private)){throw 'Payload path escaped workspace.'};NoLinks $dest
        if(Test-Path -LiteralPath $dest) {
            $old=FileHash $dest
            $new=FileHash $source
            if(@($manifest.shared) -contains $rel -and $old -ne $new){throw "Different standalone shared helper already installed: $rel"}
            $saved=Join-Path $backup $rel;New-Item -ItemType Directory -Force -Path (Split-Path -Parent $saved)|Out-Null
            Copy-Item -LiteralPath $dest -Destination $saved
        }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest)|Out-Null
        Copy-Item -LiteralPath $source -Destination $dest -Force
    }
    if(-not $text.Contains($begin)) {
        $main=[regex]::Match($text,'(?m)^if __name__ == ["'']__main__["'']:')
        $at=if($main.Success){$main.Index}else{$text.Length}
        Put $op ($text.Insert($at,$block))
    }
    Put (Join-Path $magicHome ($manifest.family+'.json')) ($manifest|ConvertTo-Json -Depth 10)
    Write-Host 'Installed privately. Rebuild is required; the current game EXE is unchanged.'
} elseif($Action -eq 'Uninstall') {
    foreach($rel in $manifest.files){SafeRemove (Join-Path $private $rel) $private}
    SafeRemove (Join-Path $magicHome ($manifest.family+'.json')) $magicHome
    $remaining=@(Get-ChildItem -LiteralPath (Join-Path $private 'nx2\pmagic_sites') -Filter '*.json' -File -ErrorAction SilentlyContinue)
    if(-not $remaining) {
        $clean=[regex]::Replace($text,'(?ms)^# >>> Personal Magic Mods\r?\n.*?^# <<< Personal Magic Mods\r?\n?','')
        Put $op $clean
        foreach($rel in $manifest.shared){SafeRemove (Join-Path $private $rel) $private}
    }
    Write-Host 'Removed this source mod privately. Rebuild is required to remove it from the game EXE.'
} else {
    $log=Join-Path $magicHome ('build-'+(Get-Date -Format yyyyMMdd-HHmmss)+'.log')
    foreach($v in @(Get-ChildItem Env: | Where-Object {$_.Name -like 'LONGSHOT_*' -or $_.Name -like 'HOOKSHOT_*' -or $_.Name -in @('RX_CPM','EMSDK','PYTHONHOME','PYTHONPATH','OOT_WORK')})){Remove-Item -LiteralPath ('Env:'+$v.Name)}
    $env:RX_CPM=Join-Path $private 'cpm';$env:PYTHONIOENCODING='utf-8'
    $em=Join-Path $private 'emsdk';if(Test-Path -LiteralPath $em){$env:EMSDK=$em}
    $argv=@('-I','-u',(Join-Path $private 'nx2\make_game.py'),'--update',$Game,'--work',(Join-Path $magicHome 'work'),'--log',$log,'--no-prepare-shaders')
    if($platform -eq 'hookshot') {
        $rec=$state.original_hookshot_record
        if($rec.fsr){$argv+='--fsr'}
        foreach($key in @('HOOKSHOT_NGX_SDK','HOOKSHOT_FFX_SDK')){if($rec.env.$key){Set-Item -LiteralPath ('Env:'+$key) -Value ([string]$rec.env.$key)}}
        $builderHome=Join-Path $Game '.hookshot_builder_home'
        if(Test-Path -LiteralPath $builderHome){$env:HOOKSHOT_SETUP_BASE=([IO.File]::ReadAllText($builderHome)).Trim()}
        $env:HOOKSHOT_KEEP_BUILD_FILES='1'
    } else {$env:LONGSHOT_KEEP_BUILD_FILES='1'}
    Write-Host 'Building through your existing native builder; this explicitly updates the selected game executable.'
    Push-Location -LiteralPath $private
    try { & ([string]$state.python) @argv; $buildExit=$LASTEXITCODE }
    finally { Pop-Location }
    if($buildExit -ne 0){throw "Build failed; retain $log. Do not claim the new mod is active."}
    Write-Host 'Build command completed. Verify the strict pmagic_patches sites in the log, then test gameplay.'
}
Write-Host ('Workspace: '+$magicHome)
Write-Host 'Existing Hyrule HUD Suite Manager and original builder tools were not updated.'
