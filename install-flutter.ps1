# Flutter Installation Script for Windows
# This script automates Flutter SDK installation, PATH setup, and initial verification
# Run as Administrator for best results (optional but recommended)

Write-Host "=== Flutter Windows Installation Script ===" -ForegroundColor Cyan
Write-Host ""

# Configuration
$FlutterInstallPath = "C:\src\flutter"
$FlutterDownloadUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip"
$TempZipPath = "$env:TEMP\flutter_windows.zip"

# Step 1: Check if Git is installed (required by Flutter)
Write-Host "[1/7] Checking for Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version 2>$null
    Write-Host "  [OK] Git is installed: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Git is NOT installed!" -ForegroundColor Red
    Write-Host "  Please install Git from https://git-scm.com/download/win" -ForegroundColor Red
    Write-Host "  Then re-run this script." -ForegroundColor Red
    exit 1
}

# Step 2: Check if Flutter already exists
Write-Host "[2/7] Checking existing Flutter installation..." -ForegroundColor Yellow
if (Test-Path "$FlutterInstallPath\bin\flutter.bat") {
    Write-Host "  [WARNING] Flutter already exists at $FlutterInstallPath" -ForegroundColor Yellow
    $response = Read-Host "  Do you want to reinstall? (y/n)"
    if ($response -ne 'y') {
        Write-Host "  Skipping download. Using existing installation." -ForegroundColor Cyan
        $SkipDownload = $true
    } else {
        Write-Host "  Removing existing installation..." -ForegroundColor Yellow
        Remove-Item -Path $FlutterInstallPath -Recurse -Force -ErrorAction SilentlyContinue
        $SkipDownload = $false
    }
} else {
    $SkipDownload = $false
}

# Step 3: Download Flutter SDK
if (-not $SkipDownload) {
    Write-Host "[3/7] Downloading Flutter SDK..." -ForegroundColor Yellow
    Write-Host "  URL: $FlutterDownloadUrl" -ForegroundColor Gray
    Write-Host "  This may take a few minutes..." -ForegroundColor Gray
    
    try {
        # Use WebClient for progress (or Invoke-WebRequest if preferred)
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($FlutterDownloadUrl, $TempZipPath)
        Write-Host "  [OK] Download complete" -ForegroundColor Green
    } catch {
        Write-Host "  [ERROR] Download failed: $_" -ForegroundColor Red
        exit 1
    }

    # Step 4: Extract Flutter SDK
    Write-Host "[4/7] Extracting Flutter SDK to $FlutterInstallPath..." -ForegroundColor Yellow
    try {
        # Create parent directory
        $parentDir = Split-Path -Parent $FlutterInstallPath
        New-Item -ItemType Directory -Path $parentDir -Force -ErrorAction SilentlyContinue | Out-Null
        
        # Extract (the zip contains a 'flutter' folder, so extract to parent)
        Expand-Archive -Path $TempZipPath -DestinationPath $parentDir -Force
        Write-Host "  [OK] Extraction complete" -ForegroundColor Green
        
        # Cleanup
        Remove-Item -Path $TempZipPath -Force -ErrorAction SilentlyContinue
    } catch {
        Write-Host "  [ERROR] Extraction failed: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[3/7] Skipping download (using existing)" -ForegroundColor Cyan
    Write-Host "[4/7] Skipping extraction (using existing)" -ForegroundColor Cyan
}

# Step 5: Add Flutter to PATH (User environment variable)
Write-Host "[5/7] Adding Flutter to PATH..." -ForegroundColor Yellow
$FlutterBin = "$FlutterInstallPath\bin"

# Check if already in PATH
$currentUserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($currentUserPath -like "*$FlutterBin*") {
    Write-Host "  [OK] Flutter is already in PATH" -ForegroundColor Green
} else {
    try {
        [Environment]::SetEnvironmentVariable('Path', "$currentUserPath;$FlutterBin", 'User')
        Write-Host "  [OK] Added $FlutterBin to user PATH" -ForegroundColor Green
    } catch {
        Write-Host "  [ERROR] Failed to update PATH: $_" -ForegroundColor Red
    }
}

# Add to current session PATH
if ($env:Path -notlike "*$FlutterBin*") {
    $env:Path += ";$FlutterBin"
    Write-Host "  [OK] Added Flutter to current session PATH" -ForegroundColor Green
}

# Step 6: Set Android SDK environment variables (common default path)
Write-Host "[6/7] Setting Android SDK environment variables..." -ForegroundColor Yellow
$AndroidSdkPath = Join-Path $env:LOCALAPPDATA "Android\Sdk"

if (Test-Path $AndroidSdkPath) {
    [Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $AndroidSdkPath, 'User')
    [Environment]::SetEnvironmentVariable('ANDROID_HOME', $AndroidSdkPath, 'User')
    $env:ANDROID_SDK_ROOT = $AndroidSdkPath
    $env:ANDROID_HOME = $AndroidSdkPath
    Write-Host "  [OK] Set ANDROID_SDK_ROOT=$AndroidSdkPath" -ForegroundColor Green
} else {
    Write-Host "  [WARNING] Android SDK not found at default location: $AndroidSdkPath" -ForegroundColor Yellow
    Write-Host "    Please install Android Studio and set ANDROID_SDK_ROOT manually if needed." -ForegroundColor Yellow
}

# Step 7: Run Flutter Doctor
Write-Host "[7/7] Running Flutter Doctor..." -ForegroundColor Yellow
Write-Host ""
try {
    & "$FlutterBin\flutter.bat" doctor -v
    Write-Host ""
    Write-Host "=== Installation Complete ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Close and reopen PowerShell (to refresh PATH)" -ForegroundColor White
    Write-Host "  2. Install Android Studio from: https://developer.android.com/studio" -ForegroundColor White
    Write-Host "  3. Run 'flutter doctor --android-licenses' to accept Android licenses" -ForegroundColor White
    Write-Host "  4. Create an Android Virtual Device (AVD) in Android Studio" -ForegroundColor White
    Write-Host "  5. Run 'flutter emulators' to see available emulators" -ForegroundColor White
    Write-Host "  6. Run 'flutter run' in your project directory" -ForegroundColor White
    Write-Host ""
} catch {
    Write-Host "  [ERROR] Flutter doctor failed: $_" -ForegroundColor Red
    Write-Host "  Try running 'flutter doctor' manually after reopening PowerShell" -ForegroundColor Yellow
}
