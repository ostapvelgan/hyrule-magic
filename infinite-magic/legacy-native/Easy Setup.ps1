param([string]$Executable='', [string]$Nup='', [string]$Tools='', [string]$Python='',
      [ValidateSet('Ask','Yes','No')][string]$RebuildAnswer='Ask')
$ErrorActionPreference='Stop'
function Clean([string]$s) {
    $s=$s.Trim()
    if($s.Length -ge 2 -and (($s[0] -eq '"' -and $s[$s.Length-1] -eq '"') -or ($s[0] -eq "'" -and $s[$s.Length-1] -eq "'"))){$s=$s.Substring(1,$s.Length-2)}
    return [IO.Path]::GetFullPath($s)
}
function Same([string]$a,[string]$b){return $a -and $b -and (Clean $a).TrimEnd('\') -ieq (Clean $b).TrimEnd('\')}
function ReadJson([string]$p){if(Test-Path -LiteralPath $p){return Get-Content -Raw -LiteralPath $p | ConvertFrom-Json};return $null}
function Digest([string]$s){$h=[Security.Cryptography.SHA256]::Create();try{return (-join($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($s))|ForEach-Object{$_.ToString('x2')}))}finally{$h.Dispose()}}
$mod=ReadJson (Join-Path $PSScriptRoot 'mod.json')
Write-Host '';Write-Host ('  '+$mod.name) -ForegroundColor Cyan
Write-Host '  Close the native game and builder. Your Suite Manager will not be updated.'
if(-not $Executable){$Executable=Read-Host '1. Drag the GAME''S hookshot.exe or longshot.exe here, then press Enter'}
$Executable=Clean $Executable
if(-not(Test-Path -LiteralPath $Executable -PathType Leaf) -or [IO.Path]::GetFileName($Executable) -notin @('hookshot.exe','longshot.exe')){throw 'Drop the game executable named hookshot.exe or longshot.exe (not the Builder/Launcher).'}
$game=Split-Path -Parent $Executable
if((Split-Path -Leaf $game) -eq 'bin'){$game=Split-Path -Parent $game}
if(-not(Test-Path -LiteralPath (Join-Path $game 'romfs'))){throw 'The selected EXE is not beside an existing native game. Drop that game''s EXE.'}
$platform=if([IO.Path]::GetFileName($Executable) -ieq 'hookshot.exe'){'hookshot'}else{'longshot'}
$state=ReadJson (Join-Path $game '.personal-magic\workspace.json')
$settings=ReadJson (Join-Path $game '.personal-magic\easy-setup.json')
if(-not $Nup){$Nup=Read-Host '2. Drag your game''s .nup file here, then press Enter'}
$Nup=Clean $Nup
if(-not(Test-Path -LiteralPath $Nup -PathType Leaf) -or [IO.Path]::GetExtension($Nup) -ine '.nup'){throw 'Choose an existing .nup file.'}
Write-Host ('  Game found: '+$game)
if($state){$Tools=[string]$state.tools;$Python=[string]$state.python}
$hookRecord=ReadJson (Join-Path $game '.hookshot_build.json')
if($platform -eq 'hookshot' -and -not $hookRecord){throw 'This Hookshot game has no build record. Build it once through its normal Builder first.'}
if(-not $Tools -and $hookRecord){$Tools=[string]$hookRecord.tools;$Python=[string]$hookRecord.python}
if(-not $Tools -and $platform -eq 'longshot') {
    # Read the existing Manager selection only to find the tools that include
    # the user's current HUD mods. Never write a Manager file or its mod store.
    $selection=ReadJson (Join-Path $env:LOCALAPPDATA 'HyruleHUDSuite\manager\selection.json')
    if($selection -and (Same ([string]$selection.game) $game)) {
        $Tools=[string]$selection.tools
        $key=(Clean $Tools).TrimEnd('\').ToLowerInvariant()+'|'+(Clean $game).TrimEnd('\').ToLowerInvariant()
        $private=Join-Path $env:LOCALAPPDATA ('HyruleHUDSuite\manager\targets\'+(Digest $key).Substring(0,24)+'\build-tools')
        if(Test-Path -LiteralPath (Join-Path $private 'nx2\make_game.py')){$Tools=$private}
    }
    if(-not $Tools) {
        $homes=@((Join-Path $env:LOCALAPPDATA 'LongshotLauncher'))
        if($env:LONGSHOT_LAUNCHER_HOME){$homes+=$env:LONGSHOT_LAUNCHER_HOME}
        $p=$game
        for($i=0;$p -and $i -lt 6;$i++){$homes+=Join-Path $p 'LongshotLauncher-data';$homes+=$p;$p=Split-Path -Parent $p}
        $candidates=@()
        foreach($launcherHome in @($homes|Select-Object -Unique)) {
            $j=ReadJson (Join-Path $launcherHome 'builds.json');if(-not $j){continue}
            $builds=if($j.Builds){$j.Builds}elseif($j -is [array]){$j}else{@()}
            foreach($b in $builds) {
                if(-not(Same ([string]$b.Folder) $game)){continue}
                $v=[string]$b.Version
                if(-not $v -or $v -match '[\\/:]'){continue}
                foreach($tag in @($v,('v'+$v.TrimStart('v')))|Select-Object -Unique) {
                    $base=Join-Path $launcherHome ('toolchains\'+$tag)
                    $tc=ReadJson (Join-Path $base 'toolchain.json');if(-not $tc){continue}
                    $run=if($tc.run){[string]$tc.run}else{'LongshotBuilder/LongshotBuilder.exe'}
                    if([IO.Path]::IsPathRooted($run) -or $run -match '(^|[\\/])\.\.([\\/]|$)'){throw 'Unsafe toolchain path in Launcher metadata.'}
                    $t=Join-Path (Split-Path -Parent (Join-Path $base $run)) 'tools'
                    if(Test-Path -LiteralPath (Join-Path $t 'nx2\make_game.py')){$candidates+=$t}
                }
            }
        }
        $candidates=@($candidates|Sort-Object -Unique)
        if($candidates.Count -eq 1){$Tools=$candidates[0]}
        elseif($candidates.Count -gt 1){throw 'Several toolchains match this game; no version was guessed.'}
    }
}
if(-not $Tools){$Tools=Read-Host 'Build record not found. Drag the matching builder TOOLS folder here'}
$Tools=Clean $Tools
if(-not(Test-Path -LiteralPath (Join-Path $Tools 'nx2\make_game.py'))){throw 'Matching build tools were not found.'}
if(-not $Python){$Python=Join-Path $Tools 'python\python.exe'}
if(-not(Test-Path -LiteralPath $Python)){
    $origin=ReadJson (Join-Path $Tools 'manager-origin.json')
    if($origin.source){$Python=Join-Path ([string]$origin.source) 'python\python.exe'}
}
if(-not(Test-Path -LiteralPath $Python)){$Python=Read-Host 'Drag your builder''s python.exe here'}
$Python=Clean $Python
Write-Host ('  Matching tools: '+$Tools)
Write-Host '  Installing only this mod into a private copy of those tools...'
& (Join-Path $PSScriptRoot 'Manage.ps1') -Action Install -Game $game -Tools $Tools -Python $Python
$config=@{game=$game;executable=$Executable;nup=$Nup;platform=$platform}
[IO.File]::WriteAllText((Join-Path $game '.personal-magic\easy-setup.json'),($config|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
Write-Host '';Write-Host 'INSTALLED. Your current game executable has not changed yet.' -ForegroundColor Green
Write-Host 'The NUP is kept read-only as the recovery input. Rebuild uses the game files already retained by this game.'
Write-Host 'You may install the other magic mod first, then rebuild both together once.'
$answer=if($RebuildAnswer -eq 'Ask'){Read-Host '3. Run the native rebuild now? [Y/N]'}else{$RebuildAnswer}
if($answer -match '^(?i)y(es)?$') {
    & (Join-Path $PSScriptRoot 'Manage.ps1') -Action Rebuild -Game $game
} else {
    Write-Host 'Rebuild skipped. The new mod is not active in the existing EXE yet.'
    Write-Host 'When ready, run Rebuild.cmd and give it the same game folder.'
}
