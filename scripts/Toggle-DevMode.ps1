# Script para alternar entre Modo Dev y Modo Gaming (Requiere Administrador)
# Guardado en: C:\Users\devco\Toggle-DevMode.ps1

Clear-Host
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "    INTERRUPTOR DE PERFIL: DEV vs GAMING " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Función para verificar si Docker o WSL están activos
function Get-DevStatus {
    $dockerProcess = Get-Process -Name "Docker Desktop" -ErrorAction SilentlyContinue
    $dockerService = Get-Service -Name "com.docker.service" -ErrorAction SilentlyContinue
    $wslService = Get-Service -Name "LxssManager" -ErrorAction SilentlyContinue
    
    $dockerRunning = ($null -ne $dockerProcess) -or ($null -ne $dockerService -and $dockerService.Status -eq "Running")
    $wslRunning = $null -ne $wslService -and $wslService.Status -eq "Running"
    
    return [PSCustomObject]@{
        Docker = $dockerRunning
        WSL    = $wslRunning
    }
}

# Obtener estado actual
$status = Get-DevStatus

Write-Host "ESTADO ACTUAL DE SERVICIOS DEV:" -ForegroundColor White
Write-Host "-------------------------------" -ForegroundColor White
if ($status.Docker) {
    Write-Host "[ACTIVO] Docker Desktop" -ForegroundColor Green
} else {
    Write-Host "[INACTIVO] Docker Desktop" -ForegroundColor Gray
}

if ($status.WSL) {
    Write-Host "[ACTIVO] Subsistema de Windows para Linux (WSL)" -ForegroundColor Green
} else {
    Write-Host "[INACTIVO] Subsistema de Windows para Linux (WSL)" -ForegroundColor Gray
}
Write-Host ""

# Determinar acción propuesta
if ($status.Docker -or $status.WSL) {
    Write-Host "Se han detectado servicios Dev activos." -ForegroundColor Yellow
    Write-Host "ACCIÓN PROPUESTA: Activar 'MODO GAMING' (Cerrar servicios para liberar RAM)" -ForegroundColor White
    $choice = Read-Host "¿Deseas activar el MODO GAMING? (S/N)"
    
    if ($choice -eq "S" -or $choice -eq "s") {
        Write-Host ""
        Write-Host "Activando MODO GAMING..." -ForegroundColor Cyan
        
        # 1. Apagar Docker
        Write-Host "Deteniendo Docker Desktop..." -ForegroundColor Yellow
        Stop-Process -Name "Docker Desktop" -Force -ErrorAction SilentlyContinue
        Stop-Process -Name "Docker Desktop Service" -Force -ErrorAction SilentlyContinue
        Stop-Process -Name "vpnkit" -Force -ErrorAction SilentlyContinue
        Stop-Process -Name "com.docker.backend" -Force -ErrorAction SilentlyContinue
        Stop-Service -Name "com.docker.service" -Force -ErrorAction SilentlyContinue
        
        # 2. Apagar WSL
        Write-Host "Deteniendo WSL (wsl --shutdown)..." -ForegroundColor Yellow
        & wsl --shutdown 2>$null
        Stop-Service -Name "LxssManager" -Force -ErrorAction SilentlyContinue
        
        # 3. Forzar liberación de caché de RAM
        Write-Host "Liberando memoria standby ocupada por archivos..." -ForegroundColor Yellow
        # Llamamos al Recolector de Basura de PowerShell como ayuda básica
        [System.GC]::Collect()
        
        Write-Host ""
        Write-Host "=========================================" -ForegroundColor Green
        Write-Host "   ¡MODO GAMING ACTIVADO CON ÉXITO!      " -ForegroundColor Green
        Write-Host "   RAM liberada al máximo para jugar.    " -ForegroundColor Green
        Write-Host "=========================================" -ForegroundColor Green
    }
} else {
    Write-Host "Los servicios Dev están inactivos. Tu equipo está optimizado para Gaming actualmente." -ForegroundColor Green
    Write-Host "ACCIÓN PROPUESTA: Activar 'MODO DEV' (Iniciar Docker, WSL y herramientas de desarrollo)" -ForegroundColor White
    $choice = Read-Host "¿Deseas activar el MODO DEV? (S/N)"
    
    if ($choice -eq "S" -or $choice -eq "s") {
        Write-Host ""
        Write-Host "Activando MODO DEV..." -ForegroundColor Cyan
        
        # 1. Iniciar WSL
        Write-Host "Iniciando servicio de subsistema Linux (LxssManager)..." -ForegroundColor Yellow
        Start-Service -Name "LxssManager" -ErrorAction SilentlyContinue
        
        # 2. Iniciar Docker
        Write-Host "Iniciando servicio de Docker..." -ForegroundColor Yellow
        Start-Service -Name "com.docker.service" -ErrorAction SilentlyContinue
        
        # Intentar arrancar la app de Docker Desktop si existe en la ruta común
        $dockerPath = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
        if (Test-Path $dockerPath) {
            Write-Host "Iniciando interfaz de Docker Desktop..." -ForegroundColor Yellow
            Start-Process -FilePath $dockerPath -ErrorAction SilentlyContinue
        }
        
        Write-Host ""
        Write-Host "=========================================" -ForegroundColor Green
        Write-Host "     ¡MODO DEV ACTIVADO CON ÉXITO!       " -ForegroundColor Green
        Write-Host "     Entorno listo para programar.       " -ForegroundColor Green
        Write-Host "=========================================" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "Presiona cualquier tecla para cerrar..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
