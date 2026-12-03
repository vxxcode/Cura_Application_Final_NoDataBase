# Cura: Buy. Sell. Care. (Flutter)

A charity-integrated marketplace. Sellers pick a charity and a donation percentage (10%-100%, 5% steps); every sale sends that share to the charity.

## Run it

1. `flutter create --project-name cura .`  (once; adds android/ and ios/)
2. `flutter pub get`
3. `dart run tool/setup_android.dart`  (once; enables notifications in the Android project)
4. `dart run flutter_launcher_icons`  (generates the app icon for Android and iOS from `assets/icon/`)
5. `flutter run`  or  `flutter build apk --release`

## Demo logins (a 6-digit code arrives as a phone notification)
- Member: `demo` / `Demo@1234`
- Admin: `admin` / `Admin@1234` (Admin dashboard + Finance under More)

## Security in this prototype
- Salted PBKDF2-HMAC-SHA256 password hashes, password policy and strength meter
- One-time codes (OTP) for sign-in, registration and password reset: 5-minute expiry, 5 tries, resend cooldown
- Account lockout after 5 wrong passwords (5 minutes), auto sign-out after 10 minutes idle
- Role checks inside the data layer (admin-only actions, order ownership), input sanitising
- Theme is per user and resets to light on sign-out

IMPORTANT: everything runs on the device. A real launch needs a backend and an SMS provider so codes, accounts and listings are shared and verified server-side.
