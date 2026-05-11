param(
  [int]$Port = 5300
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$webDir = Join-Path $root "build\web"

Push-Location $root
try {
  flutter build web
  Write-Host "Serving Smart Plant at http://127.0.0.1:$Port"
  python -m http.server $Port --bind 127.0.0.1 --directory $webDir
}
finally {
  Pop-Location
}
