# Anadkat Academy — Flutter (iOS & Android)

Cross-platform Flutter remake of the MIT Sir's Anadkat Academy Kotlin/Compose Android app (`app/`), sharing the exact same Firebase Auth flow, custom Firestore database ID, security rules schema, chunked Base64 media/PDF storage, fonts, branding, and dual Teacher/Student portals.

## Features Ported
- **Authentication**: Username & password sign-in/registration (`@users.anadkatacademy.app`) + Google Sign-In (`google_sign_in` v7).
- **Role-Gated Onboarding**: Student / Parent & Admin / Teacher flows with branch (GGC, Gota, New Ranip), board (CBSE, ICSE/ISC, GSEB, IB), grade (6th–12th), and stream auto-matching.
- **Pending Faculty Approval**: Real-time listener screen unlocked automatically when the Main Admin approves access.
- **Teacher / Admin Portal** (4 tabs + adaptive tablet `NavigationRail`):
  - **Analytics**: Main Admin teacher approval card, 57-batch seeding, branch/board filters, KPI cards, fee collection bar, board-wise bar chart, and "Needs Attention" list.
  - **Attendance**: Date stepper, subject input, branch/board filters, P/A/L toggles, "Mark All Present", and batch save with aggregate deltas.
  - **Fees & List**: Search, branch/fee filters, student enrollment dialog, contact dialer buttons, annual fee editor, transactional fee payment recording, and receipt history.
  - **HW & Exams**: Homework posting with image compression (max 1280px JPEG ≤ 2 MB) or PDF upload (chunked Base64) + external links, PDF submission review dialog, batch test result publishing, and exam update broadcasting.
- **Student / Parent Portal** (5 tabs + adaptive tablet `NavigationRail`):
  - **Home**: Hero greeting with animated attendance donut ring, pending PDF alert banner, KPI cards, quick actions, and latest exam update.
  - **Attend**: Monthly attendance calendar grid + live session history.
  - **HW & Tests**: Homework viewer, PDF upload/resubmission dialog, teacher feedback display, score trend line chart, and test result cards.
  - **Fees**: Annual tuition ledger progress bar and official receipts.
  - **Updates & Profile**: Local OS exam notifications toggle (iOS & Android), live exam updates feed, Dark Mode toggle (persisted), About Academy page, and editable profile.
- **About the Academy**: Story, boards/programs, highlights, all 3 Ahmedabad branches with Call & Maps links, Social Hub, and YouTube.

## Firebase Setup (Required Before Running Against Live Data)

This app connects to the existing custom Firestore database ID:
```
ai-studio-android-anadkata-6bdb4fc5-7879-4452-8fb2-06bd2fc6cbfb
```

Because `GoogleService-Info.plist` and `google-services.json` are not checked into the repo, connect the Flutter app to your Firebase project:

1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Run inside `flutter_app/`:
   ```bash
   flutterfire configure --platforms=ios,android
   ```
   - The database ID `ai-studio-android-anadkata-6bdb4fc5-7879-4452-8fb2-06bd2fc6cbfb` is stored separately in `lib/firebase_config.dart`, so running `flutterfire configure` will not overwrite it.
3. **iOS Google Sign-In URL Scheme**:
   In `ios/Runner/Info.plist`, add your `REVERSED_CLIENT_ID` from `ios/Runner/GoogleService-Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>com.googleusercontent.apps.YOUR_REVERSED_CLIENT_ID</string>
       </array>
     </dict>
   </array>
   ```
4. **Bundle ID**:
   Update `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj` (Xcode) if you want it to match your Apple Developer team / Firebase iOS app registration.

## Running & Building

```bash
cd flutter_app
flutter pub get
flutter analyze
flutter test

# Run on simulator / device
flutter run

# Build iOS IPA (requires macOS + Xcode)
flutter build ipa
```
