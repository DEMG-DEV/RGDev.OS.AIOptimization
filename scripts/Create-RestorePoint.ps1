# Script para crear Punto de Restauración
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  CREACIÓN DE PUNTO DE RESTAURACIÓN      " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

try {
    Write-Host "Habilitando Restauración del Sistema en C:..." -ForegroundColor Yellow
    Enable-ComputerRestore -Drive "C:\"
    
    Write-Host "Creando el Punto de Restauración 'AntigravitySystemOptimization'..." -ForegroundColor Yellow
    Checkpoint-Computer -Description "AntigravitySystemOptimization" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    
    Write-Host ""
    Write-Host "¡Punto de restauración creado con éxito!" -ForegroundColor Green
    Write-Host "Ahora puedes proceder con las optimizaciones de forma segura." -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "ERROR: No se pudo crear el punto de restauración." -ForegroundColor Red
    Write-Host "Detalle: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Asegúrate de que no se haya creado otro punto de restauración en las últimas 24 horas" -ForegroundColor Yellow
    Write-Host "(Windows limita la creación a un punto por día a menos que se fuerce)." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Presiona cualquier tecla para cerrar esta ventana..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
