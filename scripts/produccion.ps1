param(
    [ValidateSet('Config','Up','Estado','Down','VersionAPI')][string]$Accion = 'Up',
    [string]$Carpeta = (Join-Path (Split-Path -Parent $PSScriptRoot) 'servidor-tienda'),
    [ValidateSet('2.0','2.1','3.0')][string]$Version
)
$ErrorActionPreference = 'Stop'
function Invoke-Compose {
    docker compose -f compose.prod.yaml @args
    if ($LASTEXITCODE) { throw "Docker terminó con código $LASTEXITCODE." }
}
Push-Location -LiteralPath $Carpeta
try {
    if (!(Test-Path -LiteralPath .env)) { throw 'Copia .env.example a .env y configura Docker Hub y MySQL.' }
    switch ($Accion) {
        Config { Invoke-Compose config --quiet }
        Up {
            Invoke-Compose pull
            Invoke-Compose up -d --wait --wait-timeout 180
        }
        Estado { Invoke-Compose ps }
        Down { Invoke-Compose down }
        VersionAPI {
            if (!$Version) { throw 'Indica -Version.' }
            $anterior = Get-Content .env -Raw
            $nuevo = if ($anterior -match '(?m)^API_TAG=') {
                $anterior -replace '(?m)^API_TAG=[^\r\n]*', "API_TAG=$Version"
            } else { $anterior.TrimEnd() + "`r`nAPI_TAG=$Version`r`n" }
            Set-Content .env -Value $nuevo -Encoding utf8
            try {
                Invoke-Compose pull api
                Invoke-Compose up -d --no-deps --wait --wait-timeout 90 api
            } catch {
                Set-Content .env -Value $anterior -Encoding utf8 -NoNewline
                Invoke-Compose up -d --no-deps --wait --wait-timeout 90 api
                throw
            }
        }
    }
} finally { Pop-Location }
