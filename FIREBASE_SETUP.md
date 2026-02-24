# Firebase Configuration Guide

## Development Mode (Current Setup)
- Uses mock Firebase configuration
- No real Firebase project required
- All data is simulated in-memory
- Perfect for development and testing

## Switching to Production Mode

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Firestore Database
4. Add your Flutter app to the project

### 2. Update Firebase Configuration
1. Replace the mock config in `lib/firebase_options.dart` with your real Firebase config
2. You can get this from Firebase Console → Project Settings → General → Your apps

### 3. Enable Production Mode in WalletService
1. Open `lib/services/wallet_service.dart`
2. Change `static const bool _isDevelopment = true;` to `false`

### 4. Set Firestore Security Rules
Add these basic rules in Firebase Console → Firestore → Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Users can read/write their own borrowings
    match /borrowings/{borrowingId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
  }
}
```

### 5. Add Authentication (Optional but Recommended)
For a production app, add Firebase Authentication:
1. Enable Authentication in Firebase Console
2. Add `firebase_auth` dependency
3. Implement user authentication flow

## Current Development Features
- ✅ Mock wallet balance ($100.00)
- ✅ Mock outstanding fines ($25.00)
- ✅ Mock transaction history (4 transactions)
- ✅ Mock active borrowings (2 books)
- ✅ All wallet operations work seamlessly
- ✅ No Firebase errors or offline issues

## Production Benefits
- ✅ Real-time data synchronization
- ✅ Multi-user support
- ✅ Data persistence across devices
- ✅ Secure user authentication
- ✅ Scalable Firestore database