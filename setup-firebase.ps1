# Firebase Setup Assistant for Ten Thousand Hours

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   Ten Thousand Hours - Firebase Setup Assistant" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""

# Check if Firebase CLI is installed
Write-Host "Checking Firebase CLI installation..." -ForegroundColor Yellow
$firebaseVersion = & firebase --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Firebase CLI not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Firebase CLI first:" -ForegroundColor Yellow
    Write-Host "  npm install -g firebase-tools" -ForegroundColor White
    Write-Host ""
    Write-Host "If npm is not installed, download Node.js from:" -ForegroundColor Yellow
    Write-Host "  https://nodejs.org/" -ForegroundColor White
    exit 1
} else {
    Write-Host "✅ Firebase CLI installed: $firebaseVersion" -ForegroundColor Green
}

# Check if FlutterFire CLI is installed
Write-Host "Checking FlutterFire CLI installation..." -ForegroundColor Yellow
$flutterfireVersion = & flutterfire --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ FlutterFire CLI not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Installing FlutterFire CLI..." -ForegroundColor Yellow
    dart pub global activate flutterfire_cli
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Failed to install FlutterFire CLI" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ FlutterFire CLI installed successfully" -ForegroundColor Green
} else {
    Write-Host "✅ FlutterFire CLI installed: $flutterfireVersion" -ForegroundColor Green
}

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   Step 1: Firebase Login" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Opening browser for Firebase authentication..." -ForegroundColor Yellow
Write-Host ""

firebase login

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Firebase login failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Successfully logged in to Firebase!" -ForegroundColor Green
Write-Host ""

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   Step 2: Configure Firebase for Flutter" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will:" -ForegroundColor Yellow
Write-Host "  1. Show your Firebase projects" -ForegroundColor White
Write-Host "  2. Let you select or create a project" -ForegroundColor White
Write-Host "  3. Configure platforms (select 'web')" -ForegroundColor White
Write-Host "  4. Generate firebase_options.dart" -ForegroundColor White
Write-Host ""
Write-Host "Press Enter to continue..." -ForegroundColor Yellow
Read-Host

flutterfire configure

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ FlutterFire configuration failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Firebase configured successfully!" -ForegroundColor Green
Write-Host ""

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   Setup Complete!" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Go to Firebase Console: https://console.firebase.google.com" -ForegroundColor White
Write-Host "  2. Enable Authentication (Email/Password)" -ForegroundColor White
Write-Host "  3. Enable Cloud Firestore" -ForegroundColor White
Write-Host "  4. Let me know when ready to continue!" -ForegroundColor White
Write-Host ""
Write-Host "Firebase Console: https://console.firebase.google.com" -ForegroundColor Cyan
Write-Host ""
