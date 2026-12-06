$ErrorActionPreference = 'Stop'

Write-Host "ANDYCO DIGITAL STORE - Publicar en GitHub" -ForegroundColor Cyan
Write-Host "Este script sube el contenido de esta carpeta al repositorio que hayas creado en GitHub." -ForegroundColor Gray

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git no está instalado o no está en PATH. Instala Git for Windows y vuelve a abrir PowerShell."
}

$repoUrl = Read-Host "Pega la URL HTTPS del repositorio GitHub (ej. https://github.com/usuario/andyco-digital-store.git)"
if ($repoUrl -notmatch '^https://github\.com/[^/]+/[^/]+?(\.git)?$') {
    throw "La URL no parece ser un repositorio GitHub HTTPS válido. No incluyas tokens ni credenciales."
}

if (-not (Test-Path ".git")) {
    git init
    if ($LASTEXITCODE -ne 0) { throw "No se pudo inicializar Git." }
}

git branch -M main
if ($LASTEXITCODE -ne 0) { throw "No se pudo establecer la rama main." }

git add .
if ($LASTEXITCODE -ne 0) { throw "No se pudieron preparar los archivos." }

git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
    Write-Host "No hay cambios nuevos para confirmar." -ForegroundColor Yellow
} else {
    git commit -m "Initial commit - ANDYCO DIGITAL STORE"
    if ($LASTEXITCODE -ne 0) { throw "No se pudo crear el commit. Configura primero tu nombre y correo en Git si Git lo solicita." }
}

$existingOrigin = git remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0 -and $existingOrigin) {
    git remote set-url origin $repoUrl
} else {
    git remote add origin $repoUrl
}
if ($LASTEXITCODE -ne 0) { throw "No se pudo configurar el remoto origin." }

git push -u origin main
if ($LASTEXITCODE -ne 0) { throw "El envío a GitHub falló. Revisa el acceso del navegador/Git Credential Manager y vuelve a ejecutar el script." }

Write-Host "Publicado correctamente en: $repoUrl" -ForegroundColor Green
Write-Host "Siguiente paso: conecta el repositorio desde https://dashboard.render.com/" -ForegroundColor Cyan
