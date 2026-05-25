# Script para recopilar informacion de hardware y software y generar un prompt para IA
# Guardado en: C:\Users\devco\optimization\Get-SystemPromptData.ps1

$ErrorActionPreference = "SilentlyContinue"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "     CAPTURADOR DE DATOS DE SISTEMA      " -ForegroundColor Cyan
Write-Host "         PARA OPTIMIZACION CON IA        " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Recopilando especificaciones de hardware y software..." -ForegroundColor Yellow

# 1. Obtener informacion basica de CPU y Sistema Operativo
$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor

$cpuName = $cpu.Name
$cpuClock = $cpu.MaxClockSpeed
$cpuCores = $cpu.NumberOfCores
$cpuLogical = $cpu.NumberOfLogicalProcessors
$cpuInfo = "$cpuName at $cpuClock MHz ($cpuCores Cores / $cpuLogical Threads)"

$osCaption = $os.Caption
$osArch = $os.OSArchitecture
$osBuild = $os.BuildNumber
$osInfo = "$osCaption ($osArch) - Build $osBuild"

# 2. Obtener informacion de Memoria RAM
$computerSystem = Get-CimInstance Win32_ComputerSystem
$totalRamGB = [Math]::Round($computerSystem.TotalPhysicalMemory / 1GB, 2)
$freeRamBytes = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory * 1KB
$freeRamGB = [Math]::Round($freeRamBytes / 1GB, 2)
$usedRamGB = [Math]::Round($totalRamGB - $freeRamGB, 2)
$ramPercentage = [Math]::Round(($usedRamGB / $totalRamGB) * 100, 1)

$ramSpeeds = Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Speed -Maximum
$ramSpeed = if ($ramSpeeds.Maximum) { "$($ramSpeeds.Maximum) MHz" } else { "No detectada" }

# 3. Obtener informacion de Discos de forma segura y tolerante a fallos
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" # Unidades locales
$diskDetails = foreach ($disk in $disks) {
    $driveLetter = $disk.DeviceID
    $totalGB = [Math]::Round($disk.Size / 1GB, 2)
    $freeGB = [Math]::Round($disk.FreeSpace / 1GB, 2)
    $usedGB = [Math]::Round($totalGB - $freeGB, 2)
    $pctFree = [Math]::Round(($freeGB / $totalGB) * 100, 1)
    
    # Intentar detectar si es SSD o HDD de forma segura
    $mediaType = "Desconocido"
    # Consultar MSFT_PhysicalDisk a traves de almacenamiento
    $driveIndex = (Get-Partition -DriveLetter $driveLetter[0]).DiskNumber
    if ($null -ne $driveIndex) {
        $physDisk = Get-PhysicalDisk -DeviceNumber $driveIndex -ErrorAction SilentlyContinue
        if ($physDisk) {
            $mediaType = $physDisk.MediaType
        }
    }
    
    [PSCustomObject]@{
        Drive     = $driveLetter
        Type      = $mediaType
        TotalGB   = $totalGB
        FreeGB    = $freeGB
        UsedGB    = $usedGB
        PctFree   = $pctFree
    }
}

# 4. Obtener programas pesados en Ejecucion actual (Docker, Steam, WSL, Ollama, IDEs)
$heavyProcessNames = @("docker", "wsl", "ollama", "steam", "clickup", "chrome", "msedge", "firefox", "code", "rider", "visualstudio", "discord", "spotify")
$activeProcesses = Get-Process | Where-Object { $heavyProcessNames -contains $_.ProcessName.ToLower() } | 
    Group-Object ProcessName | 
    Select-Object Name, @{Name="Count";Expression={$_.Count}}, @{Name="WorkingSet(MB)";Expression={[Math]::Round(($_.Group | Measure-Object WorkingSet -Sum).Sum / 1MB, 2)}} |
    Sort-Object "WorkingSet(MB)" -Descending

# 5. Obtener programas configurados en el Arranque automatico (Startup / Registro)
$startupApps = New-Object System.Collections.Generic.List[PSCustomObject]

# Claves de Registro HKCU y HKLM
$regPaths = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
)
foreach ($path in $regPaths) {
    if (Test-Path $path) {
        $props = Get-ItemProperty -Path $path
        foreach ($name in $props.PSObject.Properties.Name) {
            if ($name -notin @("PSPath", "PSParentPath", "PSChildName", "PSProvider", "PSDrive")) {
                $startupApps.Add([PSCustomObject]@{
                    Name = $name
                    Path = $props.$name
                    Source = if ($path -like "HKCU*") { "Registro de Usuario (HKCU)" } else { "Registro de Sistema (HKLM)" }
                })
            }
        }
    }
}

# Carpeta de Inicio del Usuario (Startup Folder)
$startupFolder = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
if (Test-Path $startupFolder) {
    $files = Get-ChildItem -Path $startupFolder -File
    foreach ($file in $files) {
        $startupApps.Add([PSCustomObject]@{
            Name = $file.Name
            Path = $file.FullName
            Source = "Carpeta de Inicio (Startup Folder)"
        })
    }
}

# 6. Construir el archivo de salida con el Prompt de IA
$outputPath = Join-Path $PSScriptRoot "ia_prompt.md"

$markdownContent = @"
# PROMPT DE OPTIMIZACION DE WINDOWS 11 - ENTRADA DE IA

> [!IMPORTANT]
> **INSTRUCCION PARA EL USUARIO:** Copia todo el contenido de este archivo (incluido este prompt) y pegalo en tu sesion de IA favorita junto con el archivo **`ai_optimization_playbook.md`** para generar un diagnostico y plan de accion adaptado a este equipo.

---

## 1. Especificaciones Tecnicas del Equipo

*   **Sistema Operativo:** $osInfo
*   **Procesador (CPU):** $cpuInfo
*   **Memoria RAM Total:** $totalRamGB GB ($ramSpeed)
*   **Estado de RAM Actual:** $usedRamGB GB Usados / $freeRamGB GB Libres ($ramPercentage% en uso)

### Almacenamiento y Discos Locales
| Unidad | Tipo (SSD/HDD) | Capacidad Total | Espacio Libre | Espacio Usado | % Libre |
| :--- | :--- | :--- | :--- | :--- | :--- |
"@

foreach ($disk in $diskDetails) {
    $drive = $disk.Drive
    $type = $disk.Type
    $total = $disk.TotalGB
    $free = $disk.FreeGB
    $used = $disk.UsedGB
    $pct = $disk.PctFree
    $markdownContent += "`r`n| **$drive** | $type | $total GB | $free GB | $used GB | $pct% |"
}

$markdownContent += @"


---

## 2. Diagnostico de Procesos Activos y Recursos

### Procesos Criticos en Ejecucion Actual
| Proceso | Instancias | Consumo RAM (MB) |
| :--- | :---: | :--- |
"@

foreach ($proc in $activeProcesses) {
    $procName = $proc.Name
    $procCount = $proc.Count
    $procRAM = $proc.'WorkingSet(MB)'
    $markdownContent += "`r`n| $procName | $procCount | $procRAM MB |"
}

$markdownContent += @"


### Aplicaciones Cargadas en el Inicio (Startup)
| Aplicacion | Ubicacion/Comando | Origen |
| :--- | :--- | :--- |
"@

foreach ($app in $startupApps) {
    # Sanitizar rutas para no romper la tabla de Markdown
    $cleanPath = $app.Path -replace '\\', '\\' -replace '\|', '/'
    $appName = $app.Name
    $appSource = $app.Source
    $markdownContent += "`r`n| **$appName** | $cleanPath | $appSource |"
}

$markdownContent += @"


---

## 3. INSTRUCCION DE IA (PROMPT)

Actua como **Antigravity**, mi especialista en arquitectura y optimizacion de sistemas. He ejecutado un script de recopilacion de hardware y software en mi maquina Windows 11 y te he provisto de los datos reales de rendimiento arriba, ademas de nuestro **`ai_optimization_playbook.md`** en esta misma base de conocimientos.

Por favor, realiza lo siguiente:
1.  **Analiza la Ficha Tecnica**: Identifica los cuellos de botella de mi equipo basados en la RAM libre, tipo de disco principal (SSD vs HDD) y los programas en ejecucion.
2.  **Identifica los Culpables**: Evalua que programas del arranque automatico o procesos activos son prescindibles o estan ahogando mi hardware.
3.  **Genera un Plan de Accion a la Medida**:
    *   Si tengo WSL2 o Docker, limitalo en RAM y CPUs segun las pautas de recursos de mi playbook.
    *   Propon las deshabilitaciones de inicio del Registro o carpeta de Inicio correspondientes.
    *   Configura la memoria virtual (Pagefile) de forma optima (ej. forzar solo en SSD principal, nunca en HDD).
4.  **Genera los Scripts Personalizados**: Entrega los scripts limpios de PowerShell para crear el punto de restauracion y aplicar la optimizacion.
"@

# Escribir el archivo
$markdownContent | Out-File -FilePath $outputPath -Encoding utf8 -Force

Write-Host ""
Write-Host "PROCESO COMPLETADO!" -ForegroundColor Green
Write-Host "Los datos de tu sistema han sido recopilados y estructurados con exito." -ForegroundColor Green
Write-Host "Se ha creado el archivo: " -NoNewline -ForegroundColor Gray
Write-Host "$outputPath" -ForegroundColor Cyan
Write-Host "Abre este archivo, copia su contenido y usalo en tu IA para optimizar cualquier PC." -ForegroundColor Yellow
Write-Host ""
Write-Host "Presiona cualquier tecla para continuar..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
