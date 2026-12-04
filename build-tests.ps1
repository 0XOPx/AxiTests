param()

$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot
$AxiCommand = Get-Command "axi.bat" -ErrorAction SilentlyContinue

if (-not $AxiCommand) {
    throw "Axi was not found on PATH. Install Axi or run this script through the GitHub Actions workflow."
}

$Projects = @(
    Get-ChildItem -Path $Root -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName "axi.toml") } |
        Sort-Object Name
)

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
        & $AxiCommand.Source build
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
