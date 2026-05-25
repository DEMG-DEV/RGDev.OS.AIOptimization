# Script de Optimización General del Sistema (Requiere Administrador)
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "    OPTIMIZACIÓN INTEGRAL DEL SISTEMA    " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Ajuste de Plan de Energía
Write-Host "[1/4] Configurando Plan de Energía..." -ForegroundColor Yellow
try {
    # Intentar habilitar Ultimate Performance (Rendimiento Máximo)
    Write-Host "Intentando habilitar 'Rendimiento Máximo'..." -ForegroundColor Gray
    $ultimateGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"
    & powercfg -duplicatescheme $ultimateGuid 2>$null
    & powercfg -activescheme $ultimateGuid 2>$null
    
    # Comprobar si se aplicó
    $active = & powercfg /getactivescheme
    if ($active -like "*$ultimateGuid*") {
        Write-Host "¡Plan 'Rendimiento Máximo' activado con éxito!" -ForegroundColor Green
    } else {
        # Fallback a High Performance (Alto Rendimiento)
        Write-Host "Rendimiento Máximo no soportado por hardware/BIOS. Activando 'Alto Rendimiento'..." -ForegroundColor Gray
        $highGuid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
        & powercfg -duplicatescheme $highGuid 2>$null
        & powercfg -activescheme $highGuid 2>$null
        Write-Host "¡Plan 'Alto Rendimiento' activado con éxito!" -ForegroundColor Green
    }
} catch {
    Write-Host "Error al configurar plan de energía: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# 2. Ajustes de Registro para Gaming y Rendimiento
Write-Host "[2/4] Aplicando optimizaciones de Registro (HAGS, Game Mode, Latencia)..." -ForegroundColor Yellow
try {
    # Habilitar HAGS (Hardware Accelerated GPU Scheduling)
    Write-Host "Habilitando Programación de GPU Acelerada por Hardware (HAGS)..." -ForegroundColor Gray
    $graphicsPath = "HKLM:\System\CurrentControlSet\Control\GraphicsDrivers"
    Set-ItemProperty -Path $graphicsPath -Name "HwSchMode" -Value 2 -ErrorAction SilentlyContinue
    
    # Habilitar Game Mode
    Write-Host "Habilitando Modo de Juego de Windows..." -ForegroundColor Gray
    $gameBarPath = "HKCU:\Software\Microsoft\GameBar"
    if (-not (Test-Path $gameBarPath)) { New-Item -Path $gameBarPath -Force | Out-Null }
    Set-ItemProperty -Path $gameBarPath -Name "AllowAutoGameMode" -Value 1 -ErrorAction SilentlyContinue

    # Desactivar red throttling para evitar lag en juegos multijugador y descargas rápidas
    Write-Host "Optimizando ancho de banda de red y responsividad..." -ForegroundColor Gray
    $sysProfilePath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    Set-ItemProperty -Path $sysProfilePath -Name "NetworkThrottlingIndex" -Value 0xffffffff -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysProfilePath -Name "SystemResponsiveness" -Value 0 -ErrorAction SilentlyContinue

    # Dar prioridad a los procesos de videojuegos
    Write-Host "Optimizando prioridad de CPU/GPU para videojuegos..." -ForegroundColor Gray
    $gamesTaskPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    Set-ItemProperty -Path $gamesTaskPath -Name "GPU Priority" -Value 8 -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $gamesTaskPath -Name "Priority" -Value 6 -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $gamesTaskPath -Name "Scheduling Category" -Value "High" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $gamesTaskPath -Name "SFIO Priority" -Value "High" -ErrorAction SilentlyContinue

    Write-Host "¡Ajustes de Registro aplicados con éxito!" -ForegroundColor Green
} catch {
    Write-Host "Error al modificar claves de registro: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# 3. Configuración de Memoria Virtual (Pagefile) en SSD C:
Write-Host "[3/4] Configurando archivo de paginación (Pagefile) estático en SSD..." -ForegroundColor Yellow
try {
    # Desactivar la administración automática del archivo de paginación
    Write-Host "Desactivando gestión automática del Pagefile..." -ForegroundColor Gray
    $computerSystem = Get-CimInstance Win32_ComputerSystem
    $computerSystem | Set-CimInstance -Property @{AutomaticManagedPagefile = $False} -ErrorAction Stop

    # Quitar cualquier Pagefile en disco D: (HDD lento) para evitar tirones
    Write-Host "Buscando y quitando Pagefile en el disco D: (HDD lento)..." -ForegroundColor Gray
    $pageFileD = Get-CimInstance Win32_PageFileSetting -Filter "Name like 'D:%'"
    if ($pageFileD) {
        $pageFileD | Remove-CimInstance -ErrorAction SilentlyContinue
        Write-Host "¡Pagefile eliminado de D: con éxito!" -ForegroundColor Green
    } else {
        Write-Host "No se detectó Pagefile en el disco D:. Correcto." -ForegroundColor Gray
    }

    # Configurar archivo de paginación estático en C: (SSD) - Inicial 8GB, Máximo 16GB
    Write-Host "Estableciendo archivo de paginación estático en C: (SSD) [Min: 8GB, Max: 16GB]..." -ForegroundColor Gray
    $pageFileC = Get-CimInstance Win32_PageFileSetting -Filter "Name like 'C:%'"
    if ($pageFileC) {
        $pageFileC | Set-CimInstance -Property @{InitialSize = 8192; MaximumSize = 16384} -ErrorAction Stop
    } else {
        New-CimInstance -ClassName Win32_PageFileSetting -Property @{Name = 'C:\pagefile.sys'; InitialSize = 8192; MaximumSize = 16384} -ErrorAction Stop
    }
    Write-Host "¡Archivo de paginación estático en C: configurado correctamente!" -ForegroundColor Green
} catch {
    Write-Host "Error al configurar Pagefile: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Nota: Si acabas de desactivar la gestión automática, puede requerir un reinicio para aplicarse del todo." -ForegroundColor Yellow
}
Write-Host ""

# 4. Limpieza de archivos temporales
Write-Host "[4/4] Limpiando temporales del sistema..." -ForegroundColor Yellow
try {
    $tempPaths = @(
        "$env:SystemRoot\Temp",
        "$env:LOCALAPPDATA\Temp"
    )
    
    foreach ($path in $tempPaths) {
        if (Test-Path $path) {
            Write-Host "Limpiando $path..." -ForegroundColor Gray
            Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue | 
                Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    Write-Host "¡Limpieza de temporales completada!" -ForegroundColor Green
} catch {
    Write-Host "Error durante la limpieza: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "   ¡OPTIMIZACIÓN FINALIZADA CON ÉXITO!   " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Nota: Se recomienda reiniciar el equipo para aplicar todos los cambios de memoria y HAGS." -ForegroundColor Yellow
Write-Host ""
Write-Host "Presiona cualquier tecla para cerrar esta ventana..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
