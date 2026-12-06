param([ValidateSet('Config','Up','Estado','Logs','Down','Comprobar')][string]$Accion = 'Up')
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    if (!(Test-Path -LiteralPath .env)) {
        $config = Get-Content .env.example -Raw
        $config.Replace('DB_PASSWORD=cambiar', 'DB_PASSWORD=' + [guid]::NewGuid().ToString('N')).Replace('MYSQL_ROOT_PASSWORD=cambiar-root', 'MYSQL_ROOT_PASSWORD=' + [guid]::NewGuid().ToString('N')) |
            Set-Content .env -Encoding ascii
    }
    switch ($Accion) {
        Config { docker compose config --quiet }
        Up { docker compose up -d --build --wait --wait-timeout 180 }
        Estado { docker compose ps }
        Logs { docker compose logs --tail 50 api db }
        Down { docker compose down }
        Comprobar {
            $config = docker compose config --format json
            if ($LASTEXITCODE) { throw 'Compose no pudo resolver la configuración.' }
            $servicios = ($config | Out-String | ConvertFrom-Json).services
            $url = "http://localhost:$($servicios.web.ports[0].published)"
            $salud = Invoke-RestMethod "$url/api/health"
            if ($salud.estado -ne 'ok' -or $salud.almacenamiento -ne 'mysql (db)') { throw 'La API no confirma MySQL.' }
            $salud
            Invoke-RestMethod "$url/api/productos" | Write-Output
            $adminer = Invoke-WebRequest -UseBasicParsing "http://localhost:$($servicios.adminer.ports[0].published)"
            Write-Host "Adminer HTTP $($adminer.StatusCode)"
        }
    }
    if ($LASTEXITCODE) { throw "Docker terminó con código $LASTEXITCODE." }
} finally { Pop-Location }
