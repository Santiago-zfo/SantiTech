param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9][a-z0-9_-]+$')][string]$Usuario,
    [ValidateSet('2.0','2.1','3.0')][string]$Version = '3.0',
    [switch]$Publicar
)
$ErrorActionPreference = 'Stop'
function Invoke-Docker {
    docker @args
    if ($LASTEXITCODE) { throw "Docker terminó con código $LASTEXITCODE." }
}
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $api = "${Usuario}/api-tienda:${Version}"
    $web = "${Usuario}/web-tienda:${Version}"
    Invoke-Docker build --build-arg "APP_VERSION=$Version" -t $api ./backend
    if ($Version -ne '2.1') { Invoke-Docker build -t $web ./frontend }
    if ($Publicar) {
        Invoke-Docker push $api
        if ($Version -ne '2.1') { Invoke-Docker push $web }
    }
} finally { Pop-Location }
