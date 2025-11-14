# Firebase Setup Guide for Ten Thousand Hours

## Phase 1 Days 6-7: Firebase Integration

This guide walks you through setting up Firebase for your Ten Thousand Hours app, including Authentication and Firestore database.

---

## Step 1: Create Firebase Project (5 minutes)

### 1.1 Go to Firebase Console
1. Visit: https://console.firebase.google.com/
2. Click **"Add project"** or **"Create a project"**

### 1.2 Configure Project
1. **Project name**: `ten-thousand-hours` (or your preferred name)
2. Click **Continue**
3. **Enable Google Analytics**: Toggle OFF (optional for now)
4. Click **Create project**
5. Wait for project creation (15-30 seconds)
6. Click **Continue** when ready

✅ **Checkpoint**: You should see your Firebase project dashboard

---

## Step 2: Add Web App to Firebase (3 minutes)

### 2.1 Register Web App
1. In Firebase Console, click the **Web icon** (`</>`) to add a web app
2. **App nickname**: `ten-thousand-hours-web`
3. **Check** "Also set up Firebase Hosting" (optional)
4. Click **Register app**

### 2.2 Copy Web Configuration
You'll see Firebase SDK configuration like this:
```javascript
const firebaseConfig = {
  apiKey: "AIzaSy...",
  authDomain: "ten-thousand-hours.firebaseapp.com",
  projectId: "ten-thousand-hours",
  storageBucket: "ten-thousand-hours.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123"
};
```

**📋 IMPORTANT**: Keep this configuration handy! We'll use it soon.

Click **Continue to console**

✅ **Checkpoint**: Web app registered successfully

---

## Step 3: Enable Firebase Authentication (5 minutes)

### 3.1 Navigate to Authentication
1. In Firebase Console sidebar, click **Build** → **Authentication**
2. Click **Get started**

### 3.2 Enable Sign-in Methods

#### Email/Password Authentication
1. Click **Sign-in method** tab
2. Click **Email/Password**
3. Toggle **Enable** ON
4. Click **Save**

#### Google Authentication (Optional)
1. Click **Google** in the sign-in providers list
2. Toggle **Enable** ON
3. Enter **Project support email** (your email)
4. Click **Save**

✅ **Checkpoint**: Authentication methods enabled

---

## Step 4: Set Up Cloud Firestore (5 minutes)

### 4.1 Navigate to Firestore
1. In Firebase Console sidebar, click **Build** → **Firestore Database**
2. Click **Create database**

### 4.2 Choose Security Mode
**Option 1: Start in Test Mode** (Recommended for development)
- Choose **Test mode**
- Click **Next**
- ⚠️ Data will be open for 30 days (we'll add security rules later)

**Option 2: Start in Production Mode**
- Choose **Production mode**
- Click **Next**
- ⚠️ We'll need to add rules immediately

### 4.3 Select Location
1. Choose **Cloud Firestore location**: 
   - `us-central1` (recommended for US)
   - Or choose your nearest region
2. Click **Enable**
3. Wait for database creation (30-60 seconds)

✅ **Checkpoint**: Firestore database created and ready

---

## Step 5: Install Firebase CLI & FlutterFire CLI (10 minutes)

### 5.1 Install Firebase CLI

**Windows (PowerShell as Administrator)**:
```powershell
npm install -g firebase-tools
```

**If npm not installed, install Node.js first**:
1. Download: https://nodejs.org/
2. Install LTS version
3. Restart PowerShell
4. Run the npm command above

### 5.2 Login to Firebase
```bash
firebase login
```
- Opens browser for authentication
- Sign in with your Google account
- Grant permissions
- See "Success!" message

### 5.3 Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### 5.4 Verify Installation
```bash
flutterfire --version
```

✅ **Checkpoint**: Both CLIs installed successfully

---

## Step 6: Configure FlutterFire (5 minutes)

### 6.1 Navigate to Project Directory
```bash
cd c:\Users\umorrja\Downloads\ten-thousand-hours-main\ten-thousand-hours-main
```

### 6.2 Run FlutterFire Configure
```bash
flutterfire configure
```

**Follow the prompts**:
1. **Select project**: Choose `ten-thousand-hours` from the list
2. **Select platforms**: 
   - Use arrow keys to select `web`
   - Press Space to toggle selection
   - Press Enter to confirm
3. **Confirm**: Type `y` when asked to overwrite files

This command will:
- Generate `firebase_options.dart` with your configuration
- Set up Firebase for the selected platforms

### 6.3 Update for Web Support

Add web configuration to `firebase_options.dart`:

You'll need to manually add the web configuration we saved in Step 2.2.

✅ **Checkpoint**: `firebase_options.dart` generated with web config

---

## Step 7: Update Firebase Configuration (Manual)

Since FlutterFire CLI might not add web config automatically, we need to add it manually.

**Open**: `lib/firebase_options.dart`

**Replace the file content** with properly configured options including web.

I'll help you do this in the next step programmatically.

---

## Step 8: Initialize Firebase in App (2 minutes)

**Open**: `lib/main.dart`

**Uncomment Firebase initialization**:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}
```

✅ **Checkpoint**: Firebase initialized in main.dart

---

## Step 9: Test Firebase Connection (5 minutes)

### 9.1 Run the App
```bash
flutter run -d chrome
```

### 9.2 Check Console
- No Firebase errors = ✅ Success!
- If errors appear, check:
  - Firebase project ID matches
  - Web app is registered
  - Internet connection active

✅ **Checkpoint**: App runs with Firebase connected

---

## What's Next?

After completing this setup, we'll implement:

### Day 6 Afternoon:
- ✅ Firestore data model (Collections: users, skills, sessions)
- ✅ Authentication service (Sign up, Sign in, Sign out)
- ✅ Auth state management with Riverpod

### Day 7:
- ✅ Login/Signup UI screens
- ✅ Migrate SharedPreferences → Firestore
- ✅ Real-time sync
- ✅ Data backup/restore

---

## Firestore Data Structure (Preview)

```
users (collection)
  └─ {userId} (document)
      ├─ email: string
      ├─ displayName: string
      ├─ createdAt: timestamp
      └─ skills (subcollection)
          └─ {skillId} (document)
              ├─ name: string
              ├─ category: string
              ├─ emoji: string
              ├─ colorValue: number
              ├─ totalHours: number
              ├─ createdAt: timestamp
              └─ sessions (subcollection)
                  └─ {sessionId} (document)
                      ├─ date: timestamp
                      ├─ durationHours: number
                      ├─ notes: string
                      └─ skillId: string (reference)
```

---

## Security Rules (To Add Later)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      // Subcollections inherit parent's auth
      match /{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## Troubleshooting

### Error: "No Firebase App"
- **Fix**: Make sure `Firebase.initializeApp()` is called in `main()`

### Error: "Web not configured"
- **Fix**: Add web configuration to `firebase_options.dart`

### Error: "API Key not valid"
- **Fix**: Regenerate web app in Firebase Console

### Error: "Permission denied" in Firestore
- **Fix**: Check Firestore security rules (should be in test mode)

---

## Ready to Continue?

Once you've completed Steps 1-9, let me know and I'll help you:
1. ✅ Update `firebase_options.dart` with your web config
2. ✅ Create authentication service
3. ✅ Build Firestore data layer
4. ✅ Design login/signup screens
5. ✅ Migrate existing data to Firestore

---

**Time to complete**: ~30-40 minutes  
**Current status**: Ready to begin Step 1  
**Next action**: Visit Firebase Console and create project
