# TavernScribe updater for Windows.
#
# Double-click one of the .bat files next to this script:
#   "Check for updates now.bat"   checks once and installs a newer version if there is one
#   "Turn on auto-update.bat"     checks each time Windows starts (a minimized window that closes itself)
#   "Turn off auto-update.bat"    stops that
#
# What a check does: asks GitHub for the latest TavernScribe release, and if it is newer than the copy in this
# folder, downloads its zip, checks it, saves the current copy as a backup (the last 3 are kept) and puts the new
# one in its place. If anything goes wrong while copying, the old copy is put back. If World of Warcraft is
# running, nothing is changed and it tries again next time.
#
# It only ever writes to: this addon folder, a temporary folder, its own folder in
# %LOCALAPPDATA%\TavernScribeUpdater (log, backups, its auto-update copy) and, for auto-update, one shortcut in
# the Windows Startup folder. It never reads or changes your saved addon data or game settings (those live in the
# game's WTF folder, outside this one), and it never edits the .toc file: the release's own .toc is used as is.

param(
    [switch]$On,
    [switch]$Off,
    [switch]$Startup,
    [string]$AddonDir = "",
    [switch]$Stage2
)

# ---- Setting: the GitHub repository that publishes TavernScribe releases (owner/name) ----
$Repo = "jdm10is-cloud/TavernScribe"
# -------------------------------------------------------------------------------------------

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$AddonName    = "TavernScribe"
$KeepBackups  = 3
$ShortcutName = "TavernScribe auto-update.lnk"

# The TS_UPDATER_* variables exist only for testing; normally none is set.
$DataDir    = if ($env:TS_UPDATER_HOME) { $env:TS_UPDATER_HOME } else { Join-Path $env:LOCALAPPDATA "TavernScribeUpdater" }
$StartupDir = if ($env:TS_UPDATER_STARTUP) { $env:TS_UPDATER_STARTUP } else { [Environment]::GetFolderPath("Startup") }
$ApiUrl     = if ($env:TS_UPDATER_API) { $env:TS_UPDATER_API } else { "https://api.github.com/repos/$Repo/releases/latest" }
$WowPattern = if ($env:TS_UPDATER_WOW) { $env:TS_UPDATER_WOW } else { '^(wow(?!up)|worldofwarcraft)' }
$NoWait     = ($env:TS_UPDATER_NOWAIT -eq "1")

if (-not $AddonDir) { $AddonDir = $PSScriptRoot }
$AddonDir     = [IO.Path]::GetFullPath($AddonDir).TrimEnd('\')
$Toc          = Join-Path $AddonDir "$AddonName.toc"
$BackupDir    = Join-Path $DataDir "backups"
$LogFile      = Join-Path $DataDir "updater.log"
$KeptUpdater  = Join-Path $DataDir "updater.ps1"
$Shortcut     = Join-Path $StartupDir $ShortcutName

# Work from the temp folder, never from inside the addon folder (a folder in use can't be replaced).
Set-Location -LiteralPath $env:TEMP
[Environment]::CurrentDirectory = $env:TEMP

# ---- First stage: run a copy of this script from %TEMP%, so the update can replace this file ----
if (-not $Stage2) {
    $tmp = Join-Path $env:TEMP ("TavernScribeUpdater-" + [guid]::NewGuid().ToString("N") + ".ps1")
    Copy-Item -LiteralPath $PSCommandPath -Destination $tmp -Force
    $a = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp, "-Stage2", "-AddonDir", $AddonDir)
    if ($On) { $a += "-On" }
    if ($Off) { $a += "-Off" }
    if ($Startup) { $a += "-Startup" }
    & powershell.exe @a
    $code = $LASTEXITCODE
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    exit $code
}

New-Item -ItemType Directory -Force -Path $DataDir | Out-Null

function Write-Log([string]$msg) {
    Write-Host $msg
    $line = "{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg
    try { Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8 } catch { }
}

function Finish([int]$code) {
    if (-not $NoWait) {
        if ($code -eq 0) { Start-Sleep -Seconds 3 } else { Write-Host "(This window closes in 20 seconds.)"; Start-Sleep -Seconds 20 }
    }
    exit $code
}

function Get-TocVersion([string]$path) {
    foreach ($l in [IO.File]::ReadAllLines($path)) {
        if ($l -match '^\s*##\s*Version:\s*(\S+)\s*$') { return $Matches[1] }
    }
    return $null
}

function Test-VersionText([string]$v) { return ($v -match '^\d+(\.\d+)*$') }

# -1 if a is older than b, 0 if the same, 1 if newer. Parts compare as numbers: 0.43.1 is newer than 0.43,
# and 0.10 is newer than 0.9.
function Compare-Version([string]$a, [string]$b) {
    $pa = $a.Split('.'); $pb = $b.Split('.')
    $n = [Math]::Max($pa.Count, $pb.Count)
    for ($i = 0; $i -lt $n; $i++) {
        $x = 0; $y = 0
        if ($i -lt $pa.Count) { $x = [int64]$pa[$i] }
        if ($i -lt $pb.Count) { $y = [int64]$pb[$i] }
        if ($x -lt $y) { return -1 }
        if ($x -gt $y) { return 1 }
    }
    return 0
}

function Test-WowRunning {
    return (@(Get-Process | Where-Object { $_.ProcessName -match $WowPattern }).Count -gt 0)
}

function Get-FileCount([string]$dir) {
    return @(Get-ChildItem -LiteralPath $dir -Recurse -Force -File).Count
}

function Copy-Contents([string]$from, [string]$to) {
    foreach ($item in @(Get-ChildItem -LiteralPath $from -Force)) {
        Copy-Item -LiteralPath $item.FullName -Destination $to -Recurse -Force
    }
}

function Clear-Folder([string]$dir) {
    foreach ($item in @(Get-ChildItem -LiteralPath $dir -Force)) {
        Remove-Item -LiteralPath $item.FullName -Recurse -Force
    }
}

# Keep the log from growing forever.
try {
    if ((Test-Path -LiteralPath $LogFile) -and ((Get-Item -LiteralPath $LogFile).Length -gt 200KB)) {
        $keep = Get-Content -LiteralPath $LogFile -Tail 500
        Set-Content -LiteralPath $LogFile -Value $keep -Encoding UTF8
    }
} catch { }

# One check at a time (say, the startup check and a double-click at once).
$mutex = New-Object System.Threading.Mutex($false, "Local\TavernScribeUpdater")
if (-not $mutex.WaitOne(0)) { Write-Log "Another TavernScribe update check is already running, so this one stops."; Finish 0 }

# ---- Turn auto-update on or off ----
if ($Off) {
    $had = Test-Path -LiteralPath $Shortcut
    Remove-Item -LiteralPath $Shortcut -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $KeptUpdater -Force -ErrorAction SilentlyContinue
    if ($had) { Write-Log "Auto-update is off. TavernScribe will no longer check for updates when Windows starts." }
    else { Write-Log "Auto-update was already off." }
    Finish 0
}

if (-not (Test-Path -LiteralPath $Toc)) {
    if ($Startup) {
        # The addon was removed or moved: stop checking at startup.
        Remove-Item -LiteralPath $Shortcut -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $KeptUpdater -Force -ErrorAction SilentlyContinue
        Write-Log "TavernScribe is no longer in $AddonDir, so auto-update has been turned off."
        Finish 0
    }
    Write-Log "Couldn't find TavernScribe in $AddonDir. Nothing was changed."
    Finish 1
}

if ($On) {
    try {
        # The startup shortcut runs a copy kept outside the addon folder, so it can still turn itself off
        # if the addon folder is ever removed.
        Copy-Item -LiteralPath (Join-Path $AddonDir "updater.ps1") -Destination $KeptUpdater -Force
        New-Item -ItemType Directory -Force -Path $StartupDir | Out-Null
        $shell = New-Object -ComObject WScript.Shell
        $lnk = $shell.CreateShortcut($Shortcut)
        $lnk.TargetPath = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
        $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$KeptUpdater`" -Startup -AddonDir `"$AddonDir`""
        $lnk.WorkingDirectory = $env:TEMP
        $lnk.WindowStyle = 7
        $lnk.Description = "Checks for a new TavernScribe when Windows starts"
        $lnk.Save()
    } catch {
        Write-Log "Couldn't turn on auto-update: $($_.Exception.Message)"
        Finish 1
    }
    Write-Log "Auto-update is on. Each time Windows starts, TavernScribe checks for a new version and installs it."
    Write-Log "To check right now, double-click 'Check for updates now'."
    Finish 0
}

# ---- Check for a new version ----
if ($Startup -and -not $NoWait) { Start-Sleep -Seconds 30 }   # give the network a moment after logging in

$work = $null
$exitCode = 0
try {
    $installed = Get-TocVersion $Toc
    if (-not $installed -or -not (Test-VersionText $installed)) {
        Write-Log "Couldn't read the installed TavernScribe version from $Toc. Nothing was changed."
        Finish 1
    }
    Write-Log "Checking for a new TavernScribe (you have $installed)..."

    try {
        $rel = Invoke-RestMethod -Uri $ApiUrl -UseBasicParsing -TimeoutSec 30 -Headers @{ "User-Agent" = "TavernScribe-updater"; "Accept" = "application/vnd.github+json" }
    } catch {
        $status = $null
        try { $status = [int]$_.Exception.Response.StatusCode } catch { }
        if ($status -eq 404) {
            Write-Log "GitHub has no release of $Repo yet (or the repository isn't public). Nothing was changed."
        } else {
            Write-Log "Couldn't reach GitHub ($($_.Exception.Message)). Nothing was changed; it will try again next time."
        }
        Finish 1
    }

    $tag = [string]$rel.tag_name
    if ($tag -notmatch '^v(\d+(\.\d+)*)$') {
        Write-Log "The latest release has a tag ('$tag') that doesn't look like a version (v0.44, say), so it was not installed."
        Finish 1
    }
    $ver = $Matches[1]

    $cmp = Compare-Version $ver $installed
    if ($cmp -eq 0) { Write-Log "TavernScribe $installed is up to date."; Finish 0 }
    if ($cmp -lt 0) { Write-Log "The latest release ($ver) isn't newer than yours ($installed), so yours was left alone."; Finish 0 }

    $assetName = "$AddonName-$ver-forever.zip"
    $asset = @($rel.assets | Where-Object { $_.name -eq $assetName }) | Select-Object -First 1
    if (-not $asset) {
        Write-Log "TavernScribe $ver is out, but its release has no $assetName, so it was not installed."
        Finish 1
    }

    if (Test-WowRunning) {
        Write-Log "TavernScribe $ver is out, but World of Warcraft is running, so it will update next time (after the game is closed). Nothing was changed."
        Finish 0
    }

    # Download and unpack in a temporary folder.
    $work = Join-Path $env:TEMP ("TavernScribeUpdate-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    $zip = Join-Path $work $assetName
    Write-Log "Downloading TavernScribe $ver..."
    try {
        Invoke-WebRequest -Uri ([string]$asset.browser_download_url) -OutFile $zip -UseBasicParsing -TimeoutSec 120 -Headers @{ "User-Agent" = "TavernScribe-updater" }
    } catch {
        Write-Log "The download failed ($($_.Exception.Message)). Nothing was changed; it will try again next time."
        Finish 1
    }
    if ($asset.size -and ((Get-Item -LiteralPath $zip).Length -ne [int64]$asset.size)) {
        Write-Log "The download is incomplete ($((Get-Item -LiteralPath $zip).Length) of $($asset.size) bytes), so it was not installed. Nothing was changed."
        Finish 1
    }

    # Check the zip before using it: everything inside one TavernScribe folder, with a .toc of the same version.
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $names = $null
    try {
        $z = [IO.Compression.ZipFile]::OpenRead($zip)
        try { $names = @($z.Entries | ForEach-Object { $_.FullName.Replace('\', '/') }) } finally { $z.Dispose() }
    } catch {
        Write-Log "The downloaded file isn't a readable zip, so it was not installed. Nothing was changed."
        Finish 1
    }
    $bad = @($names | Where-Object { -not $_.StartsWith("$AddonName/") -or $_ -match '(^|/)\.\.(/|$)' -or $_.Contains(':') })
    if ($bad.Count -gt 0 -or -not ($names -contains "$AddonName/$AddonName.toc")) {
        Write-Log "The zip doesn't have the expected layout (a single $AddonName folder with $AddonName.toc), so it was not installed. Nothing was changed."
        Finish 1
    }
    $unpacked = Join-Path $work "unpacked"
    try {
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $unpacked)
    } catch {
        Write-Log "The zip couldn't be unpacked ($($_.Exception.Message)), so it was not installed. Nothing was changed."
        Finish 1
    }
    $newDir = Join-Path $unpacked $AddonName
    $newVer = Get-TocVersion (Join-Path $newDir "$AddonName.toc")
    if ($newVer -ne $ver) {
        Write-Log "The zip's TavernScribe.toc says version '$newVer' but the release is $ver, so it was not installed. Nothing was changed."
        Finish 1
    }

    if (Test-WowRunning) {
        Write-Log "World of Warcraft was started meanwhile, so TavernScribe $ver will update next time. Nothing was changed."
        Finish 0
    }

    # Back up the current copy, then swap.
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $backup = Join-Path $BackupDir ((Get-Date -Format "yyyyMMdd-HHmmss") + " TavernScribe $installed")
    if (Test-Path -LiteralPath $backup) { $backup = "$backup ($([guid]::NewGuid().ToString('N').Substring(0, 6)))" }
    New-Item -ItemType Directory -Force -Path $backup | Out-Null
    try {
        Copy-Contents $AddonDir $backup
        if ((Get-FileCount $backup) -ne (Get-FileCount $AddonDir)) { throw "the backup is missing files" }
    } catch {
        Write-Log "Couldn't back up the current copy ($($_.Exception.Message)), so the update was not installed. Nothing was changed."
        Remove-Item -LiteralPath $backup -Recurse -Force -ErrorAction SilentlyContinue
        Finish 1
    }

    try {
        Clear-Folder $AddonDir
        if ($env:TS_UPDATER_TEST_FAIL -eq "1") { throw "test failure while copying" }
        Copy-Contents $newDir $AddonDir
        if ((Get-TocVersion $Toc) -ne $ver -or (Get-FileCount $AddonDir) -ne (Get-FileCount $newDir)) { throw "the new copy didn't check out" }
    } catch {
        Write-Log "Something went wrong while installing $ver ($($_.Exception.Message)). Putting your old copy back..."
        try {
            Clear-Folder $AddonDir
            Copy-Contents $backup $AddonDir
            if ((Get-TocVersion $Toc) -ne $installed) { throw "the old copy didn't check out" }
            Write-Log "Your old copy ($installed) is back in place."
        } catch {
            Write-Log "Couldn't put the old copy back ($($_.Exception.Message)). It is saved in: $backup  Copy what's inside it into $AddonDir by hand."
        }
        Finish 1
    }

    # Keep only the newest backups.
    Get-ChildItem -LiteralPath $BackupDir -Directory | Sort-Object Name -Descending | Select-Object -Skip $KeepBackups |
        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }

    # Auto-update runs its own copy of this script: keep it current.
    if (Test-Path -LiteralPath $Shortcut) {
        $fresh = Join-Path $AddonDir "updater.ps1"
        if (Test-Path -LiteralPath $fresh) { Copy-Item -LiteralPath $fresh -Destination $KeptUpdater -Force -ErrorAction SilentlyContinue }
    }

    Write-Log "Updated TavernScribe from $installed to $ver. Your previous copy is saved in $backup"
} catch {
    Write-Log "Something unexpected went wrong ($($_.Exception.Message)). Log: $LogFile"
    $exitCode = 1
} finally {
    if ($work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
Finish $exitCode
