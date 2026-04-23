# ShieldHer MVP (Hackathon Build)

This is a speed-focused MVP for automatic women safety alerts using:
- Background audio monitoring
- Amplitude-based danger trigger (YAMNet-ready fallback)
- SOS pipeline (GPS + Twilio SMS + Firebase log)

## 1) Setup Instructions (Step-by-step)

1. Install Flutter (latest stable) and Android Studio.
2. In this folder, if needed, create the platform boilerplate:
   - `flutter create .`
   - Keep existing `lib/` files when prompted.
3. Add Firebase to Flutter:
   - `flutterfire configure`
   - This generates `lib/firebase_options.dart`.
4. Get packages:
   - `flutter pub get`
5. Run on Android device (physical device recommended for mic/background):
   - `flutter run`

## 2) MVP Milestone Included

- Background service using `flutter_background_service`
- Passive audio amplitude detection
- Auto SOS trigger with cooldown
- GPS capture
- Twilio SMS (with simulated fallback if keys missing)
- Firebase Realtime Database alert event logging
- Route deviation monitor (>100m) with Directions API + fallback mock route

## 3) API Keys / Secrets Placement

### Twilio and emergency number
Pass at runtime with dart-defines:

`flutter run --dart-define=TWILIO_ACCOUNT_SID=xxx --dart-define=TWILIO_AUTH_TOKEN=xxx --dart-define=TWILIO_FROM=+1xxxx --dart-define=EMERGENCY_TO=+91xxxx`

### Google Maps API key (Android)
In Android Gradle, expose `MAPS_API_KEY` manifest placeholder.
Then run:

`flutter run --dart-define=MAPS_API_KEY=AIza...`

### Firebase
Use FlutterFire CLI (`flutterfire configure`) and keep generated files.

## 4) How To Verify

1. Launch app and tap **Start Background Monitor**.
2. Create a loud sound near microphone.
3. Check:
   - In-app status shows monitoring + dB updates
   - Firebase Realtime DB `alerts` path has new event
   - SMS gets sent (or simulated log if Twilio keys absent)

## 5) Next Build Steps (in order)

1. Replace `MlService.quickDangerHeuristic` with YAMNet TFLite inference.
2. Add shake-to-alert.
3. Add fake call screen.
4. Add nearby alerts (community mesh) via Firebase query radius.
