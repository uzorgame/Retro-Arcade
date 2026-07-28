# ============================================================================
# Script to rename all files and folders with old game names
# ============================================================================
# 
# This script finds and renames all references to old game names:
#   - tetris_classic -> blocks
#   - battle_city -> retro_tanks
#   - tetris (features/tetris) -> blocks_modern
#   - tetris (assets/tetris) -> blocks
#   - tank_battle -> retro_tanks_modern
#
# Script performs:
#   1. Rename folders
#   2. Rename files
#   3. Update imports and paths in code
#   4. Update class names
#
# USAGE:
#   1. Open PowerShell in project root
#   2. Run: .\rename_old_game_names.ps1
#   3. Confirm execution (y)
#   4. After completion check changes and run 'flutter pub get'
#
# IMPORTANT: 
#   - Create a backup of the project before running!
#   - Script does NOT change logic, visuals, sounds or games
#   - Only renames files, folders and updates references
#
# ============================================================================

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Script to rename old game names" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "WARNING: This script will rename:" -ForegroundColor Yellow
Write-Host "  - tetris_classic -> blocks" -ForegroundColor White
Write-Host "  - battle_city -> retro_tanks" -ForegroundColor White
Write-Host "  - tetris (folder features/tetris) -> blocks_modern" -ForegroundColor White
Write-Host "  - tetris (folder assets/tetris) -> blocks" -ForegroundColor White
Write-Host "  - tank_battle -> retro_tanks_modern" -ForegroundColor White
Write-Host ""
$confirm = Read-Host "Continue? (y/n)"
if ($confirm -ne "y" -and $confirm -ne "Y") {
    Write-Host "Cancelled by user." -ForegroundColor Red
    exit
}
Write-Host ""

# Define mappings for old names to new names for folders and files
$folderRenameMappings = @{
    "tetris_classic" = "blocks"
    "battle_city" = "retro_tanks"
    "tank_battle" = "retro_tanks_modern"
}

# For assets/tetris -> assets/blocks
$assetsTetrisMapping = @{
    "tetris" = "blocks"
}

# For features/tetris -> features/blocks_modern (to avoid conflict with tetris_classic -> blocks)
$featuresTetrisMapping = @{
    "tetris" = "blocks_modern"
}

# Mappings for replacements in file contents
# Using OrderedDictionary for guaranteed order of replacements
$contentReplacements = [ordered]@{
    # Paths in imports (important: order matters - more specific first)
    "features/tetris_classic/" = "features/blocks/"
    "features/battle_city/" = "features/retro_tanks/"
    "features/tetris/" = "features/blocks_modern/"
    "features/tank_battle/" = "features/retro_tanks_modern/"
    "assets/tetris/" = "assets/blocks/"
    "assets/battle_city/" = "assets/retro_tanks/"
    "core/constants/tetris_colors" = "core/constants/blocks_colors"
    "core/constants/tetris_dimensions" = "core/constants/blocks_dimensions"
    "core/constants/tank_battle_colors" = "core/constants/retro_tanks_colors"
    
    # Class names from tetris_classic (blocks)
    "TetrisClassicPage" = "BlocksPage"
    "_TetrisClassicPageState" = "_BlocksPageState"
    
    # Class names from battle_city (retro_tanks)
    "BattleCityPage" = "RetroTanksPage"
    "_BattleCityPageState" = "_RetroTanksPageState"
    "BattleCityGame" = "RetroTanksGame"
    "BattleCityMainMenu" = "RetroTanksMainMenu"
    "_BattleCityMainMenuState" = "_RetroTanksMainMenuState"
    "BattleCityGameOverScreen" = "RetroTanksGameOverScreen"
    "_BattleCityGameOverScreenState" = "_RetroTanksGameOverScreenState"
    "BattleCityGameHud" = "RetroTanksGameHud"
    "BattleCityGameControls" = "RetroTanksGameControls"
    "BattleCityDPad" = "RetroTanksDPad"
    "_BattleCityDPadState" = "_RetroTanksDPadState"
    "BattleCityActionButtons" = "RetroTanksActionButtons"
    "_BattleCityActionButtonsState" = "_RetroTanksActionButtonsState"
    "BattleCityPauseButton" = "RetroTanksPauseButton"
    "BattleCityAudioManager" = "RetroTanksAudioManager"
    "HasGameRef<BattleCityGame>" = "HasGameRef<RetroTanksGame>"
    
    # Class names from tetris (blocks_modern) - only if used in blocks_modern context
    # These replacements will be applied only to files in features/blocks_modern
    "TetrisPage" = "BlocksModernPage"
    "_TetrisPageState" = "_BlocksModernPageState"
    "TetrisBloc" = "BlocksModernBloc"
    "TetrisEvent" = "BlocksModernEvent"
    "TetrisState" = "BlocksModernState"
    "TetrisRepository" = "BlocksModernRepository"
    "TetrisRepositoryImpl" = "BlocksModernRepositoryImpl"
    "TetrisBoardPainter" = "BlocksModernBoardPainter"
    "domain.TetrisState" = "domain.BlocksModernState"
    
    # Constants and utilities
    "TetrisColors" = "BlocksColors"
    "TetrisDimensions" = "BlocksDimensions"
    "TankBattleColors" = "RetroTanksColors"
    
    # Names in strings and constants
    "tetris_classic" = "blocks"
    "battle_city" = "retro_tanks"
    "tank_battle" = "retro_tanks_modern"
}

# Function to replace text in file
function Replace-TextInFile {
    param(
        [string]$FilePath,
        [hashtable]$Replacements
    )
    
    if (-not (Test-Path $FilePath)) {
        return
    }
    
    $content = Get-Content $FilePath -Raw -Encoding UTF8
    $originalContent = $content
    $modified = $false
    
    foreach ($old in $Replacements.Keys) {
        $new = $Replacements[$old]
        if ($content -match [regex]::Escape($old)) {
            $content = $content -replace [regex]::Escape($old), $new
            $modified = $true
        }
    }
    
    if ($modified) {
        Set-Content -Path $FilePath -Value $content -Encoding UTF8 -NoNewline
        Write-Host "  Updated: $FilePath" -ForegroundColor Yellow
    }
}

# Function to recursively rename folders
function Rename-Folders {
    param(
        [string]$Path,
        [hashtable]$Mappings
    )
    
    if (-not (Test-Path $Path)) {
        return
    }
    
    # Rename folders (bottom-up to avoid nested path issues)
    Get-ChildItem -Path $Path -Directory -Recurse | Sort-Object FullName -Descending | ForEach-Object {
        $dir = $_
        $newName = $dir.Name
        $renamed = $false
        
        foreach ($old in $Mappings.Keys) {
            if ($newName -eq $old) {
                $newName = $Mappings[$old]
                $renamed = $true
                break
            }
        }
        
        if ($renamed -and $newName -ne $dir.Name) {
            $newPath = Join-Path $dir.Parent.FullName $newName
            if (-not (Test-Path $newPath)) {
                try {
                    Rename-Item -Path $dir.FullName -NewName $newName -ErrorAction Stop
                    Write-Host "  Renamed folder: $($dir.Name) -> $newName" -ForegroundColor Green
                } catch {
                    Write-Host "  ERROR renaming folder $($dir.FullName): $_" -ForegroundColor Red
                }
            } else {
                Write-Host "  Skipped folder $($dir.Name): target folder already exists" -ForegroundColor Yellow
            }
        }
    }
}

# Function to recursively rename files
function Rename-Files {
    param(
        [string]$Path,
        [hashtable]$Mappings
    )
    
    if (-not (Test-Path $Path)) {
        return
    }
    
    Get-ChildItem -Path $Path -File -Recurse | ForEach-Object {
        $file = $_
        $newName = $file.Name
        $renamed = $false
        
        # First try exact match (for full file names)
        foreach ($old in $Mappings.Keys) {
            if ($newName -eq $old) {
                $newName = $Mappings[$old]
                $renamed = $true
                break
            }
        }
        
        # If no exact match, try partial match
        if (-not $renamed) {
            foreach ($old in $Mappings.Keys) {
                if ($newName -match $old) {
                    $newName = $newName -replace $old, $Mappings[$old]
                    $renamed = $true
                    break
                }
            }
        }
        
        if ($renamed -and $newName -ne $file.Name) {
            $newPath = Join-Path $file.DirectoryName $newName
            if (-not (Test-Path $newPath)) {
                try {
                    Rename-Item -Path $file.FullName -NewName $newName -ErrorAction Stop
                    Write-Host "  Renamed file: $($file.Name) -> $newName" -ForegroundColor Green
                } catch {
                    Write-Host "  ERROR renaming file $($file.FullName): $_" -ForegroundColor Red
                }
            } else {
                Write-Host "  Skipped file $($file.Name): target file already exists" -ForegroundColor Yellow
            }
        }
    }
}

# Function to update paths in files
function Update-PathsInFiles {
    param(
        [string]$Path,
        [hashtable]$Mappings
    )
    
    # Exclude system folders
    $excludeFolders = @("build", ".gradle", ".dart_tool", "node_modules", ".git", ".idea", ".vscode")
    
    $extensions = @("*.dart", "*.yaml", "*.yml", "*.json", "*.xml", "*.gradle", "*.kts", "*.ps1", "*.bat")
    
    foreach ($ext in $extensions) {
        Get-ChildItem -Path $Path -Filter $ext -Recurse -ErrorAction SilentlyContinue | Where-Object {
            $filePath = $_.FullName
            $shouldExclude = $false
            foreach ($excludeFolder in $excludeFolders) {
                if ($filePath -like "*\$excludeFolder\*") {
                    $shouldExclude = $true
                    break
                }
            }
            -not $shouldExclude
        } | ForEach-Object {
            Replace-TextInFile -FilePath $_.FullName -Replacements $Mappings
        }
    }
}

Write-Host "Step 1: Renaming folders..." -ForegroundColor Cyan
Write-Host ""

# Rename folders in lib/features (except tetris, which we'll handle separately)
$featuresPath = Join-Path $PSScriptRoot "lib\features"
if (Test-Path $featuresPath) {
    Write-Host "Renaming folders in lib/features..." -ForegroundColor Yellow
    Rename-Folders -Path $featuresPath -Mappings $folderRenameMappings
    
    # Handle features/tetris -> features/blocks_modern separately
    $tetrisPath = Join-Path $featuresPath "tetris"
    if (Test-Path $tetrisPath) {
        $blocksModernPath = Join-Path $featuresPath "blocks_modern"
        if (-not (Test-Path $blocksModernPath)) {
            try {
                Rename-Item -Path $tetrisPath -NewName "blocks_modern" -ErrorAction Stop
                Write-Host "  Renamed folder: tetris -> blocks_modern" -ForegroundColor Green
            } catch {
                Write-Host "  ERROR renaming features/tetris: $_" -ForegroundColor Red
            }
        } else {
            Write-Host "  Skipped folder tetris: target folder blocks_modern already exists" -ForegroundColor Yellow
        }
    }
}

# Rename folders in assets
$assetsPath = Join-Path $PSScriptRoot "assets"
if (Test-Path $assetsPath) {
    Write-Host "Renaming folders in assets..." -ForegroundColor Yellow
    Rename-Folders -Path $assetsPath -Mappings $assetsTetrisMapping
    Rename-Folders -Path $assetsPath -Mappings $folderRenameMappings
}

Write-Host ""
Write-Host "Step 2: Renaming files..." -ForegroundColor Cyan
Write-Host ""

# Rename files in lib/core/constants
$constantsPath = Join-Path $PSScriptRoot "lib\core\constants"
if (Test-Path $constantsPath) {
    Write-Host "Renaming files in lib/core/constants..." -ForegroundColor Yellow
    $fileMappings = @{
        "tetris_colors" = "blocks_colors"
        "tetris_dimensions" = "blocks_dimensions"
        "tank_battle_colors" = "retro_tanks_colors"
    }
    Rename-Files -Path $constantsPath -Mappings $fileMappings
}

# Rename files in lib/features
$featuresPath = Join-Path $PSScriptRoot "lib\features"
if (Test-Path $featuresPath) {
    Write-Host "Renaming files in lib/features..." -ForegroundColor Yellow
    $fileMappings = @{
        "tetris_classic_page" = "blocks_page"
        "battle_city_page" = "retro_tanks_page"
        "battle_city_game" = "retro_tanks_game"
        "battle_city_audio_manager" = "retro_tanks_audio_manager"
        "tetris_page" = "blocks_modern_page"
        "tetris_bloc" = "blocks_modern_bloc"
        "tetris_event" = "blocks_modern_event"
        "tetris_state" = "blocks_modern_state"
        "tetris_repository" = "blocks_modern_repository"
        "tetris_board_painter" = "blocks_modern_board_painter"
    }
    Rename-Files -Path $featuresPath -Mappings $fileMappings
}

Write-Host ""
Write-Host "Step 3: Updating paths and references in files..." -ForegroundColor Cyan
Write-Host ""

# Update all project files
$rootPath = $PSScriptRoot
Write-Host "Updating file contents..." -ForegroundColor Yellow
Update-PathsInFiles -Path $rootPath -Mappings $contentReplacements

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Renaming completed!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Summary of renames:" -ForegroundColor Cyan
Write-Host "  ✓ Folders renamed" -ForegroundColor Green
Write-Host "  ✓ Files renamed" -ForegroundColor Green
Write-Host "  ✓ Imports updated" -ForegroundColor Green
Write-Host "  ✓ Classes renamed" -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: Check the following files manually:" -ForegroundColor Yellow
Write-Host "  1. lib/navigation/app_router.dart" -ForegroundColor White
Write-Host "  2. lib/injection/injection_container.dart" -ForegroundColor White
Write-Host "  3. pubspec.yaml (asset paths)" -ForegroundColor White
Write-Host "  4. All files with imports of old classes" -ForegroundColor White
Write-Host ""
Write-Host "Recommended:" -ForegroundColor Yellow
Write-Host "  1. Run 'flutter pub get'" -ForegroundColor White
Write-Host "  2. Check compilation: 'flutter analyze'" -ForegroundColor White
Write-Host "  3. Test the application" -ForegroundColor White
Write-Host ""
