# Script Instalador: Despliegue del Framework de Optimización en cualquier Windows 11
# Guardado en: C:\Users\devco\optimization\Setup-OptimizationFramework.ps1

$ErrorActionPreference = "SilentlyContinue"
Clear-Host

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "    INSTALADOR DEL FRAMEWORK DE IA       " -ForegroundColor Cyan
Write-Host "         OPTIMIZACIÓN WINDOWS 11         " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Comprobar privilegios de Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ADVERTENCIA: No estás ejecutando este script como ADMINISTRADOR." -ForegroundColor Yellow
    Write-Host "Algunas funciones de automatización de carpetas de sistema podrían limitarse." -ForegroundColor Yellow
    Write-Host "Se recomienda cerrar esta ventana y abrir PowerShell como Administrador." -ForegroundColor Yellow
    Write-Host ""
}

$targetDir = $PSScriptRoot
Write-Host "Instalando en el directorio actual: " -NoNewline -ForegroundColor Gray
Write-Host "$targetDir" -ForegroundColor Cyan
Write-Host ""

# 2. Crear Estructura de Directorios Estándar
$folders = @("scripts", "reports", "backups")
foreach ($folder in $folders) {
    $path = Join-Path $targetDir $folder
    if (-not (Test-Path $path)) {
        New-Item -Path $path -ItemType Directory -Force | Out-Null
        Write-Host "[CREADO] Carpetas del sistema: \$folder" -ForegroundColor Green
    } else {
        Write-Host "[EXISTE] Carpetas del sistema: \$folder" -ForegroundColor Gray
    }
}
Write-Host ""

# 3. Mover/Organizar scripts sueltos en su lugar correcto (scripts/)
$scriptsToOrganize = @(
    "Analyze-AppData.ps1",
    "Analyze-Space.ps1",
    "Create-RestorePoint.ps1",
    "Optimize-System.ps1",
    "Toggle-DevMode.ps1"
)

$scriptsMoved = 0
foreach ($script in $scriptsToOrganize) {
    $sourcePath = Join-Path $targetDir $script
    $destPath = Join-Path (Join-Path $targetDir "scripts") $script
    
    if (Test-Path $sourcePath) {
        # Si el archivo está en la raíz, moverlo a \scripts
        Move-Item -Path $sourcePath -Destination $destPath -Force -ErrorAction SilentlyContinue
        Write-Host "[ORGANIZADO] Moviendo $script a \scripts\" -ForegroundColor Green
        $scriptsMoved++
    } elseif (Test-Path $destPath) {
        Write-Host "[OK] Script ya ubicado en \scripts\$script" -ForegroundColor Gray
    } else {
        Write-Host "[ALERTA] No se encontró el script: $script en la raíz de instalación." -ForegroundColor Yellow
    }
}

# Organizar Playbook si está en la raíz
$playbookFile = "ai_optimization_playbook.md"
$sourcePlaybook = Join-Path $targetDir $playbookFile
$destPlaybook = Join-Path (Join-Path $targetDir "reports") $playbookFile

if (Test-Path $sourcePlaybook) {
    Move-Item -Path $sourcePlaybook -Destination $destPlaybook -Force -ErrorAction SilentlyContinue
    Write-Host "[ORGANIZADO] Moviendo $playbookFile a \reports\" -ForegroundColor Green
} elseif (Test-Path $destPlaybook) {
    Write-Host "[OK] Playbook ya ubicado en \reports\$playbookFile" -ForegroundColor Gray
}

Write-Host ""

# 4. Crear archivos marcadores de backups iniciales
$backupsPath = Join-Path $targetDir "backups"
$backupReadme = Join-Path $backupsPath "README_BACKUPS.txt"
if (-not (Test-Path $backupReadme)) {
    $readmeContent = @"
Esta carpeta contiene todas las copias de seguridad del registro (.reg) y de configuraciones de sistema.
Si optimizas el sistema, asegúrate de guardar aquí los archivos originales para poder revertirlos fácilmente.
"@
    $readmeContent | Out-File -FilePath $backupReadme -Encoding utf8 -Force
}

# 5. Resumen final
Write-Host "=========================================" -ForegroundColor Green
Write-Host "       ¡INSTALACIÓN COMPLETADA!          " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Tu framework de optimización de Windows 11 asistido por IA está listo." -ForegroundColor White
Write-Host ""
Write-Host "Próximos pasos:" -ForegroundColor Yellow
Write-Host "1. Ejecuta 'Get-SystemPromptData.ps1' para recolectar los datos de hardware de este PC." -ForegroundColor Gray
Write-Host "2. Copia el archivo 'ia_prompt.md' resultante en tu IA favorita." -ForegroundColor Gray
Write-Host "3. Adjunta a la IA el archivo '\reports\ai_optimization_playbook.md' para guiarla." -ForegroundColor Gray
Write-Host "4. Guarda los scripts optimizados que la IA te devuelva dentro de '\scripts\' y ejecútalos." -ForegroundColor Gray
Write-Host ""
Write-Host "Presiona cualquier tecla para cerrar esta ventana..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
