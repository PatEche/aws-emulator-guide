param (
    [Parameter(Mandatory=$true)]
    [string]$BucketName
)

Write-Host "Verificando si el bucket '$BucketName' ya existe..." -ForegroundColor Cyan

# Verifica si el bucket existe redirigiendo errores para evitar ruido en consola
aws s3api head-bucket --bucket $BucketName 2>$null

if ($LASTEXITCODE -eq 0) {
    Write-Host "El bucket '$BucketName' ya existe. No se realizaron cambios." -ForegroundColor Yellow
} else {
    Write-Host "Creando el bucket '$BucketName'..." -ForegroundColor Green
    aws s3 mb "s3://$BucketName"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Bucket '$BucketName' creado exitosamente." -ForegroundColor Green
        aws s3 ls
    } else {
        Write-Host "Error al crear el bucket. Verifica que el emulador este corriendo." -ForegroundColor Red
    }
}
