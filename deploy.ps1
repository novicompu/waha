$ErrorActionPreference = "Stop"

# Obtener el hash corto del commit actual
$commit = git rev-parse --short HEAD

# Construir la imagen con el tag del commit y latest
docker build -t aaguayonovi/waha:$commit -t aaguayonovi/waha:latest .
if ($LASTEXITCODE -ne 0) { throw "docker build fallo (exit $LASTEXITCODE)" }

# Push con reintentos (las capas ya subidas no se repiten)
function Push-WithRetry($tag, $max = 5) {
    for ($i = 1; $i -le $max; $i++) {
        docker push $tag
        if ($LASTEXITCODE -eq 0) { return }
        Write-Host "Push de $tag fallo (intento $i/$max), reintentando..."
        Start-Sleep -Seconds 5
    }
    throw "docker push $tag fallo tras $max intentos"
}

Push-WithRetry "aaguayonovi/waha:$commit"
Push-WithRetry "aaguayonovi/waha:latest"
