# Run Media Player Service with environment variables loaded

Write-Host "=== Starting Media Player Service ===" -ForegroundColor Green
Write-Host ""

# Load environment variables from .env file
if (Test-Path .env) {
    Get-Content .env | ForEach-Object {
        if ($_ -match '^([^#][^=]+)=(.+)$') {
            $key = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($key, $value, "Process")
            Write-Host "Loaded: $key" -ForegroundColor Gray
        }
    }
    Write-Host ""
} else {
    Write-Host "Warning: .env file not found" -ForegroundColor Yellow
    Write-Host ""
}

# Run the service
Write-Host "Starting service..." -ForegroundColor Cyan
cargo run
