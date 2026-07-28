# PowerShell script to copy Battle City assets

Write-Host "Copying Battle City assets..." -ForegroundColor Green

# Create directories
New-Item -ItemType Directory -Force -Path "assets\battle_city\sprites" | Out-Null
New-Item -ItemType Directory -Force -Path "assets\battle_city\sounds" | Out-Null
New-Item -ItemType Directory -Force -Path "assets\battle_city\levels" | Out-Null

# Copy sprites
Write-Host "Copying sprites..."
Copy-Item -Path "flutter_battle_city\assets\sprites\*" -Destination "assets\battle_city\sprites\" -Force -Recurse

# Copy sounds
Write-Host "Copying sounds..."
Copy-Item -Path "flutter_battle_city\assets\sounds\*" -Destination "assets\battle_city\sounds\" -Force -Recurse

# Copy levels
Write-Host "Copying levels..."
Copy-Item -Path "flutter_battle_city\assets\levels\*" -Destination "assets\battle_city\levels\" -Force -Recurse

Write-Host "Done! Assets copied successfully." -ForegroundColor Green
















