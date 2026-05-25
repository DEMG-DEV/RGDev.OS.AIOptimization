# 🚀 Framework de Optimización de Windows 11 Asistido por IA 🤖💻

Este repositorio es un **kit de herramientas portátil y automatizado** diseñado para diagnosticar, estructurar y optimizar a fondo el rendimiento de **cualquier computadora con Windows 11**, adaptándose inteligentemente a las capacidades reales de su hardware (RAM, tipo de disco duro y aplicaciones de inicio).

---

## 🛠️ Contenido del Repositorio

El framework está organizado bajo una arquitectura profesional de optimización y mantenimiento:

```text
optimization/
├── Get-SystemPromptData.ps1        # Extractor de telemetría y generador de prompts de IA
├── Setup-OptimizationFramework.ps1  # Instalador automático de la estructura limpia
├── README.md                       # Esta guía paso a paso
├── scripts/                        # Scripts ejecutables de optimización (HAGS, Pagefile, RAM, etc.)
│   ├── Create-RestorePoint.ps1     # Habilita y crea un punto de restauración seguro
│   ├── Optimize-System.ps1         # Aplica las mejoras críticas en base a tu hardware
│   ├── Toggle-DevMode.ps1          # Interruptor rápido entre Modo Gaming y Modo Dev
│   ├── Analyze-Space.ps1           # Analiza archivos y carpetas pesadas en tu perfil
│   └── Analyze-AppData.ps1         # Escanea y audita directorios grandes en AppData
├── reports/                        # Reportes, análisis y manuales
│   └── ai_optimization_playbook.md # Manual de instrucciones de optimización para la IA
└── backups/                        # Copias de seguridad automáticas (registro y configuraciones)
```

---

## ⚡ Guía Paso a Paso para Optimizar Cualquier PC con Windows 11

Sigue estos sencillos pasos para portar y aplicar esta optimización en cualquier otra laptop o computadora de escritorio:

### Paso 1: Preparar y Copiar el Framework
1.  Comprime esta carpeta `optimization` en un archivo `.zip` (o súbela a un repositorio Git).
2.  Copia el archivo comprimido a la nueva computadora y extráelo en cualquier ubicación conveniente (por ejemplo, en `C:\optimization` o en tu carpeta de usuario `C:\Users\tu_usuario\optimization`).

### Paso 2: Inicializar el Entorno
1.  Abre **PowerShell como Administrador** en la nueva computadora.
2.  Navega a la carpeta extraída y ejecuta el instalador automático:
    ```powershell
    Set-ExecutionPolicy Bypass -Scope Process -Force
    .\Setup-OptimizationFramework.ps1
    ```
    *Esto creará la estructura de carpetas limpia (`scripts`, `reports`, `backups`) y moverá los archivos a su lugar en caso de que se hayan copiado desordenados.*

### Paso 3: Generar la Ficha Técnica para la IA
1.  En la misma ventana de PowerShell (no requiere ser Administrador), ejecuta el script de telemetría:
    ```powershell
    .\Get-SystemPromptData.ps1
    ```
    *Este script seguro analizará la CPU, el tamaño y tipo de tu disco (SSD vs HDD), la velocidad y cantidad de RAM instalada, los procesos pesados activos y todas las aplicaciones configuradas para arrancar con Windows.*
2.  Al finalizar, verás un nuevo archivo en el directorio raíz llamado **`ia_prompt.md`**.

### Paso 4: Dejar que la IA cree tu Optimización
1.  Abre el archivo **`ia_prompt.md`** recién creado y copia **todo** su contenido.
2.  Abre tu Inteligencia Artificial favorita (Gemini, Claude o ChatGPT).
3.  Pega el contenido del prompt copiado en el chat.
4.  **IMPORTANTE:** Adjunta o copia también el contenido del archivo de instrucciones de la IA ubicado en **`reports/ai_optimization_playbook.md`**.
5.  Envía el mensaje. La IA leerá la ficha técnica real de tu máquina, procesará las pautas de seguridad del playbook y te devolverá las configuraciones y scripts de optimización personalizados exactos para ese hardware específico.

### Paso 5: Aplicar y Disfrutar
1.  Guarda los scripts que te entregue la IA dentro de la carpeta `scripts/` (ej. `Optimize-System-Personalizado.ps1`).
2.  Ejecútalos como administrador.
3.  ¡Reinicia el equipo y notarás un encendido instantáneo, mayor fluidez y gigabytes de RAM liberados!

---

## 🎮 El Interruptor Inteligente: `Toggle-DevMode.ps1`
Una vez optimizado el equipo, puedes ejecutar en tu día a día el script `scripts/Toggle-DevMode.ps1` para alternar perfiles con un solo clic:
*   **Modo Gaming:** Apaga temporalmente servicios dev devoradores de RAM como **Docker Desktop** y **WSL2** para que tus videojuegos o programas pesados corran a máximos FPS.
*   **Modo Dev:** Vuelve a levantar los servicios de Docker y subsistemas Linux al instante cuando vayas a programar.

---

> [!NOTE]
> *Este framework está diseñado bajo las directrices premium de **Antigravity** (Google DeepMind), priorizando la estabilidad del sistema, la integridad de los datos y el máximo rendimiento del hardware.*
