$ErrorActionPreference = "Continue"
$projects = Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName "axi.toml") }
$failed = 0

foreach ($project in $projects) {
    Write-Host ""
    Write-Host "=== $($project.Name) ===" -ForegroundColor Cyan
    Push-Location $project.FullName

    axi check
    if ($LASTEXITCODE -ne 0) {
        Write-Host "CHECK FAILED" -ForegroundColor Red
        $failed++
        Pop-Location
        continue
    }

    axi run
    if ($LASTEXITCODE -ne 0) {
        Write-Host "RUN FAILED" -ForegroundColor Red
        $failed++
        Pop-Location
        continue
    }

    Write-Host "PASSED" -ForegroundColor Green
    Pop-Location
}

Write-Host ""
Write-Host "Completed: $($projects.Count) projects"
Write-Host "Failed: $failed"

if ($failed -gt 0) {
    exit 1
}
