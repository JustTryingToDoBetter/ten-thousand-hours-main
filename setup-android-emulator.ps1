# Android Studio & Emulator Setup Script for Flutter
# This script helps set up Android SDK components and create an AVD
# Run AFTER installing Android Studio manually

Write-Host "=== Android Emulator Setup for Flutter ===" -ForegroundColor Cyan
Write-Host ""

# Configuration
$AndroidSdkPath = if ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { Join-Path $env:LOCALAPPDATA "Android\Sdk" }
$ApiLevel = "34"  # Android 14 (latest stable as of Nov 2024)
$SystemImage = "system-images;android-$ApiLevel;google_apis;x86_64"
$AvdName = "pixel_7_api_$ApiLevel"
$DeviceProfile = "pixel_7_pro"

# Step 1: Verify Android SDK exists
Write-Host "[1/6] Checking Android SDK..." -ForegroundColor Yellow
if (-not (Test-Path $AndroidSdkPath)) {
    Write-Host "  ✗ Android SDK not found at: $AndroidSdkPath" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Please install Android Studio first:" -ForegroundColor Yellow
    Write-Host "    1. Download from: https://developer.android.com/studio" -ForegroundColor White
    Write-Host "    2. Run installer and accept all SDK components" -ForegroundColor White
    Write-Host "    3. Re-run this script" -ForegroundColor White
    exit 1
}
Write-Host "  ✓ Android SDK found: $AndroidSdkPath" -ForegroundColor Green

# Set paths
$sdkManagerPath = Join-Path $AndroidSdkPath "cmdline-tools\latest\bin\sdkmanager.bat"
$avdManagerPath = Join-Path $AndroidSdkPath "cmdline-tools\latest\bin\avdmanager.bat"
$emulatorPath = Join-Path $AndroidSdkPath "emulator\emulator.exe"

# Check for cmdline-tools (if not found, try older location)
if (-not (Test-Path $sdkManagerPath)) {
    $sdkManagerPath = Join-Path $AndroidSdkPath "tools\bin\sdkmanager.bat"
    $avdManagerPath = Join-Path $AndroidSdkPath "tools\bin\avdmanager.bat"
    
    if (-not (Test-Path $sdkManagerPath)) {
        Write-Host "  ✗ SDK Manager not found!" -ForegroundColor Red
        Write-Host "    Please install 'Android SDK Command-line Tools' via Android Studio SDK Manager" -ForegroundColor Yellow
        Write-Host "    (Tools → SDK Manager → SDK Tools tab → Android SDK Command-line Tools)" -ForegroundColor Yellow
        exit 1
    }
}

# Step 2: Accept licenses
Write-Host "[2/6] Accepting Android licenses..." -ForegroundColor Yellow
Write-Host "  (You may need to press 'y' and Enter multiple times)" -ForegroundColor Gray
try {
    $input = "y`ny`ny`ny`ny`ny`ny`ny`n"  # Pre-answer 'y' to common licenses
    $input | & $sdkManagerPath --licenses 2>&1 | Out-Null
    Write-Host "  ✓ Licenses accepted" -ForegroundColor Green
} catch {
    Write-Host "  ⚠ License acceptance may have issues, run manually: flutter doctor --android-licenses" -ForegroundColor Yellow
}

# Step 3: Install required SDK packages
Write-Host "[3/6] Installing Android SDK packages..." -ForegroundColor Yellow
Write-Host "  This may take several minutes..." -ForegroundColor Gray

$packages = @(
    "platform-tools",
    "platforms;android-$ApiLevel",
    "build-tools;34.0.0",
    "emulator",
    $SystemImage
)

foreach ($package in $packages) {
    Write-Host "  Installing: $package" -ForegroundColor Gray
    try {
        & $sdkManagerPath $package 2>&1 | Out-Null
    } catch {
        Write-Host "    ⚠ Failed to install $package" -ForegroundColor Yellow
    }
}
Write-Host "  ✓ SDK packages installed" -ForegroundColor Green

# Step 4: List available system images (verification)
Write-Host "[4/6] Verifying system image installation..." -ForegroundColor Yellow
try {
    $images = & $sdkManagerPath --list 2>&1 | Select-String "system-images;android-$ApiLevel"
    if ($images) {
        Write-Host "  ✓ System image available: $SystemImage" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ System image may not be fully installed" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ⚠ Could not verify system images" -ForegroundColor Yellow
}

# Step 5: Create AVD (Android Virtual Device)
Write-Host "[5/6] Creating Android Virtual Device (AVD)..." -ForegroundColor Yellow
try {
    # Check if AVD already exists
    $existingAvds = & $avdManagerPath list avd 2>&1 | Select-String $AvdName
    
    if ($existingAvds) {
        Write-Host "  ⚠ AVD '$AvdName' already exists" -ForegroundColor Yellow
        $response = Read-Host "  Delete and recreate? (y/n)"
        if ($response -eq 'y') {
            & $avdManagerPath delete avd -n $AvdName 2>&1 | Out-Null
            Write-Host "  Deleted existing AVD" -ForegroundColor Gray
        } else {
            Write-Host "  Skipping AVD creation" -ForegroundColor Cyan
            $SkipAvdCreation = $true
        }
    }
    
    if (-not $SkipAvdCreation) {
        # Create AVD with auto-accept
        $createCmd = "echo no | `"$avdManagerPath`" create avd -n `"$AvdName`" -k `"$SystemImage`" --device `"$DeviceProfile`" --force"
        Invoke-Expression $createCmd 2>&1 | Out-Null
        Write-Host "  ✓ AVD '$AvdName' created successfully" -ForegroundColor Green
    }
} catch {
    Write-Host "  ✗ AVD creation failed: $_" -ForegroundColor Red
    Write-Host "    You can create an AVD manually via Android Studio (Tools → Device Manager)" -ForegroundColor Yellow
}

# Step 6: List AVDs and provide launch commands
Write-Host "[6/6] Available Android Virtual Devices:" -ForegroundColor Yellow
try {
    & $avdManagerPath list avd
    Write-Host ""
    Write-Host "=== Setup Complete ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Quick commands:" -ForegroundColor Cyan
    Write-Host "  # List Flutter emulators:" -ForegroundColor White
    Write-Host "  flutter emulators" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  # Launch emulator:" -ForegroundColor White
    Write-Host "  flutter emulators --launch $AvdName" -ForegroundColor Gray
    Write-Host "  # OR directly:" -ForegroundColor White
    Write-Host "  & `"$emulatorPath`" -avd $AvdName" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  # Check connected devices:" -ForegroundColor White
    Write-Host "  flutter devices" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  # Run your Flutter app:" -ForegroundColor White
    Write-Host "  cd `"$PWD`"" -ForegroundColor Gray
    Write-Host "  flutter pub get" -ForegroundColor Gray
    Write-Host "  flutter run" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "  ✗ Could not list AVDs" -ForegroundColor Red
}
