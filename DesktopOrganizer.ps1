param(
    [switch]$Execute,
    [switch]$IncludeFolders,
    [string]$DesktopPath = [Environment]::GetFolderPath("Desktop"),
    [string]$OutputFolderName = "Desktop-Organized"
)

$ErrorActionPreference = "Stop"

$categories = [ordered]@{
    "Word" = @(".doc", ".docx", ".docm", ".dot", ".dotx", ".dotm", ".rtf")
    "Excel" = @(".xls", ".xlsx", ".xlsm", ".xlsb", ".xlt", ".xltx", ".xltm", ".csv")
    "PowerPoint" = @(".ppt", ".pptx", ".pptm", ".pot", ".potx", ".potm", ".pps", ".ppsx")
    "PDF" = @(".pdf")
    "Shortcuts" = @(".lnk", ".url", ".website")
    "Images" = @(".jpg", ".jpeg", ".png", ".gif", ".bmp", ".webp", ".tif", ".tiff", ".heic", ".svg")
    "Videos" = @(".mp4", ".mov", ".avi", ".mkv", ".wmv", ".flv", ".webm", ".m4v")
    "Audio" = @(".mp3", ".wav", ".aac", ".flac", ".m4a", ".wma", ".ogg")
    "Archives" = @(".zip", ".rar", ".7z", ".tar", ".gz", ".bz2")
    "Text-Code" = @(".txt", ".md", ".json", ".xml", ".html", ".css", ".js", ".ts", ".py", ".java", ".cs", ".cpp", ".c", ".h", ".ps1", ".bat", ".cmd")
    "Installers" = @(".exe", ".msi", ".apk", ".dmg", ".iso")
}

function Get-CategoryName {
    param([System.IO.FileSystemInfo]$Item)

    if ($Item.PSIsContainer) {
        return "Folders"
    }

    $extension = $Item.Extension.ToLowerInvariant()
    foreach ($category in $categories.Keys) {
        if ($categories[$category] -contains $extension) {
            return $category
        }
    }

    return "Other"
}

function Get-AvailablePath {
    param(
        [string]$Directory,
        [string]$Name
    )

    $candidate = Join-Path $Directory $Name
    if (-not (Test-Path -LiteralPath $candidate)) {
        return $candidate
    }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($Name)
    $extension = [System.IO.Path]::GetExtension($Name)
    $index = 1

    do {
        $candidateName = "{0} ({1}){2}" -f $baseName, $index, $extension
        $candidate = Join-Path $Directory $candidateName
        $index++
    } while (Test-Path -LiteralPath $candidate)

    return $candidate
}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "=== $Title ===" -ForegroundColor Cyan
}

if (-not (Test-Path -LiteralPath $DesktopPath)) {
    throw "Desktop path not found: $DesktopPath"
}

$outputRoot = Join-Path $DesktopPath $OutputFolderName
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$logPath = Join-Path $outputRoot "organize-log-$timestamp.csv"

$items = Get-ChildItem -LiteralPath $DesktopPath -Force |
    Where-Object {
        $_.Name -ne $OutputFolderName -and
        $_.Name -notin @("desktop.ini", "Thumbs.db") -and
        (-not $_.PSIsContainer -or $IncludeFolders)
    }

if ($items.Count -eq 0) {
    Write-Section "No items to organize"
    Write-Host "Desktop path: $DesktopPath"
    if (-not $IncludeFolders) {
        Write-Host "Tip: add -IncludeFolders to organize folders too."
    }
    exit 0
}

$plan = foreach ($item in $items) {
    $category = Get-CategoryName -Item $item
    $targetDirectory = Join-Path $outputRoot $category
    $targetPath = Get-AvailablePath -Directory $targetDirectory -Name $item.Name

    [pscustomobject]@{
        Type = if ($item.PSIsContainer) { "Folder" } else { "File" }
        Category = $category
        Name = $item.Name
        Source = $item.FullName
        Target = $targetPath
    }
}

Write-Section $(if ($Execute) { "Items to organize" } else { "Preview: items that would be organized" })
$plan | Sort-Object Category, Name | Format-Table Category, Type, Name -AutoSize

if (-not $Execute) {
    Write-Section "Preview mode: no files were moved"
    Write-Host "To organize files, run:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Execute"
    Write-Host ""
    Write-Host "To organize files and folders, run:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Execute -IncludeFolders"
    exit 0
}

Write-Section "Organizing"
New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null

$results = foreach ($entry in $plan) {
    $targetDirectory = Split-Path -Parent $entry.Target
    New-Item -ItemType Directory -Path $targetDirectory -Force | Out-Null

    try {
        Move-Item -LiteralPath $entry.Source -Destination $entry.Target -Force
        $status = "Moved"
        Write-Host "Moved: $($entry.Name) -> $($entry.Category)"
    }
    catch {
        $status = "Failed: $($_.Exception.Message)"
        Write-Warning "Failed: $($entry.Name); $($_.Exception.Message)"
    }

    [pscustomobject]@{
        Status = $status
        Type = $entry.Type
        Category = $entry.Category
        Name = $entry.Name
        Source = $entry.Source
        Target = $entry.Target
    }
}

$results | Export-Csv -Path $logPath -NoTypeInformation -Encoding UTF8

Write-Section "Done"
Write-Host "Organized folder: $outputRoot"
Write-Host "Log file: $logPath"
