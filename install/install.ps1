# Green Profiler Windows Installer (PowerShell)
# Usage: irm https://greenprofiler.github.io/install/install.ps1 | iex

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "   Installing Green Profiler CLI v1.9.2 (Rust Engine)     " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green

$installDir = "$HOME\.greenprofiler\bin"
if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}

$zipUrl = "https://github.com/greenprofiler/greenprofiler/releases/latest/download/GreenProfiler-v1.9.2-windows-x64.zip"
$tempZip = "$env:TEMP\greenprofiler.zip"
$tempExtract = "$env:TEMP\greenprofiler_extract"

Write-Host "-> Downloading Green Profiler v1.9.2 release..." -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Invoke-WebRequest -Uri $zipUrl -OutFile $tempZip -UseBasicParsing

Write-Host "-> Extracting executable..." -ForegroundColor Cyan
if (Test-Path $tempExtract) { Remove-Item -Path $tempExtract -Recurse -Force }
Expand-Archive -Path $tempZip -DestinationPath $tempExtract -Force

$exeSource = Get-ChildItem -Path $tempExtract -Filter "greenprofiler.exe" -Recurse | Select-Object -First 1
if (-not $exeSource) {
    Write-Host "[ERROR] Binary executable not found in archive." -ForegroundColor Red
    exit 1
}

Copy-Item -Path $exeSource.FullName -Destination "$installDir\greenprofiler.exe" -Force
Copy-Item -Path $exeSource.FullName -Destination "$installDir\gp.exe" -Force

# Clean temporary files
Remove-Item -Path $tempZip -Force -ErrorAction SilentlyContinue
Remove-Item -Path $tempExtract -Recurse -Force -ErrorAction SilentlyContinue

# Check PATH
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -split ';' -notcontains $installDir) {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$installDir", "User")
    $env:Path = "$env:Path;$installDir"
    Write-Host "-> Added $installDir to User PATH." -ForegroundColor Yellow
}

# Configure PowerShell profile alias so 'gp' works without collision with Get-ItemProperty
$docFolders = @(
    [Environment]::GetFolderPath("MyDocuments"),
    [System.IO.Path]::Combine($HOME, "Documents")
) | Select-Object -Unique

$aliasSnippet = @"

# Green Profiler CLI Alias
if (Get-Command greenprofiler -ErrorAction SilentlyContinue) {
    Remove-Item Alias:gp -Force -ErrorAction SilentlyContinue
    function gp { & greenprofiler @args }
}
"@

foreach ($docs in $docFolders) {
    $pPaths = @(
        [System.IO.Path]::Combine($docs, "WindowsPowerShell", "Microsoft.PowerShell_profile.ps1"),
        [System.IO.Path]::Combine($docs, "PowerShell", "Microsoft.PowerShell_profile.ps1")
    )
    foreach ($p in $pPaths) {
        try {
            $dir = [System.IO.Path]::GetDirectoryName($p)
            if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
            if (-not (Test-Path $p)) {
                Set-Content -Path $p -Value $aliasSnippet.TrimStart()
            } elseif ((Get-Content -Path $p -Raw) -notmatch "function gp") {
                Add-Content -Path $p -Value $aliasSnippet
            }
        } catch {}
    }
}

Write-Host ""
Write-Host "Green Profiler v1.9.2 successfully installed to: $installDir" -ForegroundColor Green
Write-Host "Commands available: 'greenprofiler' or 'gp'" -ForegroundColor Cyan
Write-Host "Website: https://greenprofiler.github.io" -ForegroundColor Gray
