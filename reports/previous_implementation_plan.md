# Plan de Implementación: Optimización Extrema de Windows 11 🚀

Este plan describe las acciones técnicas para optimizar a fondo tu ASUS VivoBook, liberando RAM, acelerando el arranque del sistema y liberando espacio crítico en el SSD de 256 GB, tal como se recomendó y aprobó.

---

## User Review Required

> [!IMPORTANT]
> **Acciones que realizaremos de forma segura:**
> 1. **WSL2 (.wslconfig):** Limitaremos el consumo de RAM de la máquina virtual de WSL2 a un máximo de **3 GB** (en lugar de devorar hasta 8-9 GB) y activaremos la liberación automática de memoria RAM devuelta por Linux.
> 2. **Inicio del Sistema (Startup):** Daremos de baja del arranque automático a: **Docker Desktop**, **Steam**, **ClickUp** y **Ollama**. Para seguridad, guardaremos un respaldo (archivo `.reg`) en tu carpeta de usuario antes de eliminarlos, permitiéndote revertir el cambio con un doble clic.
> 3. **Desinstalación de Flow Launcher:** Ejecutaremos el desinstalador oficial y silencioso de Flow Launcher (`Update.exe --uninstall`) y eliminaremos su carpeta residual en AppData.
> 4. **Limpieza del SSD (C:):** Ejecutaremos scripts de limpieza del sistema para vaciar temporales de Windows, caché de Windows Update, archivos `.log` viejos y temporales de usuario.

---

## Open Questions

> [!NOTE]
> No hay preguntas abiertas bloqueantes. El plan procede directamente con base en tus instrucciones de optimizar Windows 11 y desinstalar Flow Launcher.

---

## Proposed Changes

### ⚙️ Configuración del Sistema y WSL2

#### [NEW] [C:\Users\devco\.wslconfig](file:///C:/Users/devco/.wslconfig)
Crearemos el archivo de configuración global de WSL2 para gestionar de forma eficiente el motor de Docker.
```ini
[wsl2]
memory=3GB
processors=4
guiApplications=false
autoMemoryReclaim=gradual
```

### 🚀 Optimización del Inicio del Sistema (Registro de Windows)

#### [MODIFY] [Registro HKCU:\Software\Microsoft\Windows\CurrentVersion\Run](registry)
* Crearemos un respaldo del registro en `C:\Users\devco\startup_backup.reg`.
* Eliminaremos los siguientes valores para evitar el inicio automático lento:
  * `Docker Desktop`
  * `com.clickup.desktop-app`
  * `Steam`
  * `Flow.Launcher`
* Moveremos el acceso directo `Ollama.lnk` fuera de la carpeta de inicio (`AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup`) a una carpeta de respaldo `C:\Users\devco\Startup_Backup_Folder` para que solo corra cuando lo abras manualmente.

### 🗑️ Desinstalación de Flow Launcher

#### [DELETE] [Flow Launcher App Folder](file:///C:/Users/devco/AppData/Local/FlowLauncher)
* Ejecutaremos el desinstalador nativo:
  `C:\Users\devco\AppData\Local\FlowLauncher\Update.exe --uninstall -s`
* Limpiaremos los directorios residuales si quedan:
  * `C:\Users\devco\AppData\Local\FlowLauncher`
  * `C:\Users\devco\AppData\Roaming\FlowLauncher`

### 🧹 Limpieza Profunda de Almacenamiento

#### [NEW] [C:\Users\devco\clean_temp.ps1](file:///C:/Users/devco/clean_temp.ps1) (Script Temporal)
Crearemos y ejecutaremos un script seguro de PowerShell para limpiar archivos basura acumulados:
* Caché de Windows Update (`C:\Windows\SoftwareDistribution\Download`)
* Temporales del sistema (`C:\Windows\Temp`)
* Temporales del usuario (`AppData\Local\Temp`)
* Archivos log del sistema (`*.log` en carpetas temporales)
* Al finalizar el script se auto-eliminará de forma limpia.

---

## Verification Plan

### Automated Tests & Checks
Para asegurar que todo funcione de manera excelente, realizaremos los siguientes comandos de verificación tras la ejecución:
- `Test-Path C:\Users\devco\.wslconfig` (Verificar que el límite de RAM de WSL está activo).
- `Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run` (Verificar que el registro de inicio quedó limpio de apps pesadas).
- `Test-Path C:\Users\devco\AppData\Local\FlowLauncher` (Verificar que se removieron los archivos de Flow Launcher).
- Medir espacio libre en `C:` mediante `Get-CimInstance Win32_LogicalDisk` para contrastar cuántos GB de espacio libre ganamos en el SSD.

### Manual Verification
- Te pediremos que reinicies la computadora una vez que terminemos el proceso y nos comentes si notas que el encendido y el sistema en general se sienten mucho más ligeros y fluidos.
