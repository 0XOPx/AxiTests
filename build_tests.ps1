param(
    [switch]$ForceDownload
)

$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot
$ToolsDirectory = Join-Path $Root ".axi-test-tools"
$ArchivePath = Join-Path $ToolsDirectory "Axi-Windows-x64.zip"
$AxiDirectory = Join-Path $ToolsDirectory "Axi-Windows-x64"
$AxiBatch = Join-Path $AxiDirectory "axi.bat"
$AxiExecutable = Join-Path $AxiDirectory "Axi-Windows-x64.exe"
$DownloadUrl = "https://github.com/0XOPx/Axi/releases/latest/download/Axi-Windows-x64.zip"

New-Item -ItemType Directory -Path $ToolsDirectory -Force | Out-Null

if ($ForceDownload -or -not (Test-Path $AxiBatch) -or -not (Test-Path $AxiExecutable)) {
    Write-Host "Downloading the latest Axi Windows x64 release..." -ForegroundColor Cyan

    if ($ForceDownload -or -not (Test-Path $ArchivePath)) {
        Invoke-WebRequest -Uri $DownloadUrl -OutFile $ArchivePath
    }

    if (Test-Path $AxiDirectory) {
        Remove-Item $AxiDirectory -Recurse -Force
    }

    New-Item -ItemType Directory -Path $AxiDirectory -Force | Out-Null
    Expand-Archive -Path $ArchivePath -DestinationPath $AxiDirectory -Force

    if (-not (Test-Path $AxiBatch) -or -not (Test-Path $AxiExecutable)) {
        $BatchFound = Get-ChildItem -Path $AxiDirectory -Filter "axi.bat" -Recurse | Select-Object -First 1
        $ExecutableFound = Get-ChildItem -Path $AxiDirectory -Filter "Axi-Windows-x64.exe" -Recurse | Select-Object -First 1

        if ($BatchFound -and $ExecutableFound) {
            $AxiBatch = $BatchFound.FullName
            $AxiExecutable = $ExecutableFound.FullName
        }
        else {
            throw "The downloaded archive does not contain both axi.bat and Axi-Windows-x64.exe."
        }
    }
}

if (-not (Test-Path $AxiBatch)) {
    throw "axi.bat was not found: $AxiBatch"
}

if (-not (Test-Path $AxiExecutable)) {
    throw "Axi-Windows-x64.exe was not found: $AxiExecutable"
}

Write-Host ""
Write-Host "Axi executable:" -ForegroundColor Cyan
Write-Host $AxiExecutable
Write-Host "Axi launcher:" -ForegroundColor Cyan
Write-Host $AxiBatch

Write-Host ""
Write-Host "Checking the downloaded Axi executable..." -ForegroundColor Cyan
& $AxiExecutable version

if ($LASTEXITCODE -ne 0) {
    throw "The downloaded Axi executable failed its version check."
}

$Projects = Get-ChildItem -Path $Root -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "axi.toml") } |
    Sort-Object Name

if ($Projects.Count -eq 0) {
    throw "No Axi projects containing axi.toml were found."
}

$Results = @()

foreach ($Project in $Projects) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor DarkGray
    Write-Host "Building $($Project.Name)" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor DarkGray

    Push-Location $Project.FullName

    try {
        & $AxiBatch build
        $BuildExitCode = $LASTEXITCODE

        if ($BuildExitCode -eq 0) {
            Write-Host "BUILD PASSED: $($Project.Name)" -ForegroundColor Green
            $Results += [PSCustomObject]@{
                Project = $Project.Name
                Status = "PASSED"
                ExitCode = 0
            }
        }
        else {
            Write-Host "BUILD FAILED: $($Project.Name) (exit code $BuildExitCode)" -ForegroundColor Red
            $Results += [PSCustomObject]@{
                Project = $Project.Name
                Status = "FAILED"
                ExitCode = $BuildExitCode
            }
        }
    }
    catch {
        Write-Host "BUILD ERROR: $($Project.Name): $_" -ForegroundColor Red
        $Results += [PSCustomObject]@{
            Project = $Project.Name
            Status = "ERROR"
            ExitCode = 1
        }
    }
    finally {
        Pop-Location
    }
}

Write-Host ""
Write-Host "========== BUILD SUMMARY ==========" -ForegroundColor Cyan
$Results | Format-Table -AutoSize

$Passed = @($Results | Where-Object { $_.Status -eq "PASSED" }).Count
$Failed = $Results.Count - $Passed

Write-Host "Projects: $($Results.Count)"
Write-Host "Passed:   $Passed" -ForegroundColor Green
Write-Host "Failed:   $Failed" -ForegroundColor $(if ($Failed -eq 0) { "Green" } else { "Red" })

if ($Failed -gt 0) {
    exit 1
}

exit 0
