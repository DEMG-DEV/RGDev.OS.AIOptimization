# Script para analizar carpetas grandes dentro de AppData
Write-Host "Analizando carpetas dentro de AppData..." -ForegroundColor Cyan

$appDataPath = "C:\Users\devco\AppData"
$subDirs = Get-ChildItem -Path $appDataPath -Directory -Force

$results = foreach ($subDir in $subDirs) {
    # Para cada carpeta de 1er nivel (Local, Roaming, LocalLow)
    $firstLevelPath = $subDir.FullName
    $secondDirs = Get-ChildItem -Path $firstLevelPath -Directory -Force
    
    foreach ($secondDir in $secondDirs) {
        $path = $secondDir.FullName
        $files = Get-ChildItem -Path $path -File -Recurse -ErrorAction SilentlyContinue
        
        $totalSize = 0
        if ($files) {
            $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
        }
        
        [PSCustomObject]@{
            Folder = "$($subDir.Name)\$($secondDir.Name)"
            "Size(GB)" = [Math]::Round($totalSize / 1GB, 2)
            Path = $path
        }
    }
}

$results | Where-Object { $_."Size(GB)" -gt 0.1 } | Sort-Object "Size(GB)" -Descending | Format-Table -AutoSize
