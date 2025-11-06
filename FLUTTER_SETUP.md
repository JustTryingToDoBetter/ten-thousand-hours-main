# Flutter Installation Guide for Windows

This folder contains automated PowerShell scripts to set up Flutter development environment on Windows.

## Prerequisites
- Windows 10/11 with PowerShell
- Administrator rights (recommended)
- Virtualization enabled in BIOS (Intel VT-x / AMD-V)
- Stable internet connection

## Installation Steps

### Step 1: Install Git (Required)
Flutter requires Git. Download and install from: https://git-scm.com/download/win

### Step 2: Run Flutter Installation Script
Open PowerShell as Administrator and run:
```powershell
cd "C:\Users\umorrja\Downloads\ten-thousand-hours-main\ten-thousand-hours-main"
Set-ExecutionPolicy -Scope Process -Force Bypass
.\install-flutter.ps1
```

This script will:
- ✓ Download Flutter SDK (stable channel)
- ✓ Extract to `C:\src\flutter`
- ✓ Add Flutter to your PATH
- ✓ Set Android SDK environment variables
- ✓ Run `flutter doctor` for verification

**After completion:** Close and reopen PowerShell to refresh PATH.

### Step 3: Install Android Studio
1. Download from: https://developer.android.com/studio
2. Run installer and accept all default SDK components:
   - Android SDK
   - Android SDK Platform
   - Android Virtual Device (AVD)
3. Launch Android Studio and complete the setup wizard

### Step 4: Accept Android Licenses
```powershell
flutter doctor --android-licenses
```
Press `y` and Enter for each license.

### Step 5: Set Up Android Emulator
Run the Android emulator setup script:
```powershell
Set-ExecutionPolicy -Scope Process -Force Bypass
.\setup-android-emulator.ps1
```

This script will:
- ✓ Install Android SDK packages (API 34)
- ✓ Download system image (x86_64)
- ✓ Create an Android Virtual Device (AVD)
- ✓ Display launch commands

### Step 6: Run Your Flutter App
```powershell
# Fetch dependencies
flutter pub get

# List available emulators
flutter emulators

# Launch emulator (replace with your AVD name)
flutter emulators --launch pixel_7_api_34

# Wait for emulator to boot, then run app
flutter run
```

## Verification Commands

### Check Flutter installation
```powershell
flutter --version
flutter doctor -v
```

### Check connected devices
```powershell
flutter devices
```

### List configured emulators
```powershell
flutter emulators
```

## Troubleshooting

### "flutter: command not found"
- Close and reopen PowerShell
- Verify PATH includes `C:\src\flutter\bin`
- Run: `$env:Path` to check

### "Android SDK not found"
- Install Android Studio
- Set environment variable:
  ```powershell
  [Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', "$env:LOCALAPPDATA\Android\Sdk", 'User')
  ```

### Emulator performance issues
Enable Windows Hypervisor Platform (run as Administrator):
```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
Enable-WindowsOptionalFeature -Online -FeatureName WindowsHypervisorPlatform
# Reboot required
```

### "cmdline-tools not found"
Open Android Studio → Tools → SDK Manager → SDK Tools tab → Check "Android SDK Command-line Tools (latest)" → Apply

### License errors
```powershell
flutter doctor --android-licenses
```

## Quick Reference

| Command | Description |
|---------|-------------|
| `flutter doctor` | Check installation status |
| `flutter devices` | List connected devices/emulators |
| `flutter emulators` | List configured AVDs |
| `flutter emulators --launch <name>` | Start specific emulator |
| `flutter pub get` | Install dependencies |
| `flutter run` | Build and run app |
| `flutter run -d chrome` | Run app in Chrome (web) |
| `flutter clean` | Clean build artifacts |
| `flutter build apk` | Build release APK |

## Project-Specific Notes

This project (`ten-thousand-hours`) is configured with:
- Firebase integration
- Web support
- Material Design 3 theme
- Custom neon progress arc widget

After setup, you can run:
```powershell
flutter pub get
flutter run          # Run on connected device/emulator
flutter run -d chrome  # Run on web
```

## Additional Resources
- Flutter documentation: https://docs.flutter.dev
- Flutter samples: https://flutter.github.io/samples
- Android Studio guide: https://developer.android.com/studio/intro
