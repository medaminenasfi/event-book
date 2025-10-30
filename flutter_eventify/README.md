# Eventify Flutter Client

This is a minimal Flutter client for the Eventify backend. It provides:
- Browse and search events
- Event details and booking via Stripe
- Simple auth flow with OTP (calls backend)
- Profile with ticket history
- FCM initialization and locale toggle (English / French)

Notes
- The backend is expected to run at `http://10.0.2.2:4000` when using Android emulator; change `ApiService.baseUrl` for other hosts.
- Replace `StripeConstants.publishableKey` in `lib/utils/constants.dart` with your Stripe publishable key.
- To use Firebase Cloud Messaging, add Firebase config files (Android `google-services.json`, iOS `GoogleService-Info.plist`) and follow Firebase setup steps.

Run

```bash
cd flutter_eventify
flutter pub get
flutter run
```
