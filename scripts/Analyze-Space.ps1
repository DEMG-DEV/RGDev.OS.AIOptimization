# Script para analizar carpetas grandes en C:\Users\devco
Write-Host "Analizando el perfil de usuario para buscar carpetas grandes..." -ForegroundColor Cyan

$userProfile = "C:\Users\devco"
$dirs = Get-ChildItem -Path $userProfile -Directory -Force

$results = foreach ($dir in $dirs) {
    $path = $dir.FullName
    
    # Ignorar carpetas conflictivas o links circulares en AppData si es necesario, 
    # pero mejor medimos directamente archivos recursivos atrapando errores.
    $files = Get-ChildItem -Path $path -File -Recurse -ErrorAction SilentlyContinue
    
    $totalSize = 0
    if ($files) {
        $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
    }
    
    [PSCustomObject]@{
        Folder   = $dir.Name
        "Size(GB)" = [Math]::Round($totalSize / 1GB, 2)
        Path     = $path
    }
}

$results | Sort-Object "Size(GB)" -Descending | Format-Table -AutoSize
