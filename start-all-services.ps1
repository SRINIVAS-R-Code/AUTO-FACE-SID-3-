# PowerShell helper to start all services in separate windows
# Mirrors start-all-services.bat but uses PowerShell and Start-Process

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "Starting Unified Face Recognition System (PowerShell helper)..."

# Start Django Backend
$backendPath = Join-Path $repoRoot 'face-recognition-dashboard\backend'
Write-Host "Starting Django backend in new window: $backendPath"
Start-Process -WindowStyle Normal -FilePath pwsh -ArgumentList "-NoExit","-Command","Set-Location -LiteralPath '$backendPath'; python manage.py runserver 127.0.0.1:8000"

Start-Sleep -Seconds 2

# Start Face Recognition Dashboard frontend
$adminFrontendPath = Join-Path $repoRoot 'face-recognition-dashboard\frontend'
Write-Host "Starting Face Recognition Dashboard frontend in new window: $adminFrontendPath"
Start-Process -WindowStyle Normal -FilePath pwsh -ArgumentList "-NoExit","-Command","Set-Location -LiteralPath '$adminFrontendPath'; npm run dev"

Start-Sleep -Seconds 2

# Start FaceCam Control Hub frontend
$controlHubPath = Join-Path $repoRoot 'face control hub'
Write-Host "Starting FaceCam Control Hub frontend in new window: $controlHubPath"
Start-Process -WindowStyle Normal -FilePath pwsh -ArgumentList "-NoExit","-Command","Set-Location -LiteralPath '$controlHubPath'; npm run dev"

Write-Host "All start commands dispatched. Check the new windows for output."