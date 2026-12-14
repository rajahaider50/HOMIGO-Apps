# Homigo Apps (Phase 7-10)

Real Flutter source for:
- `patient/` - Homigo Patient Android app (P1-P12)
- `professional/` - Homigo Professional Android app (D1-D9)
- `shared/assets/` - brand/logo/images used by apps

## Backend (real)
- Firebase project: `homigo-care-production`
- Admin/API: `https://homigo-admin-three.vercel.app`
- WhatsApp OTP: `POST /api/otp/send`, `POST /api/otp/verify`
- Cloudinary: signed upload via `/api/upload/sign`

## Local build requirement
This environment does not include Flutter/Android SDK. Build on a machine with Flutter:
```bash
cd patient && flutter pub get && flutter run
cd professional && flutter pub get && flutter run
```

## Status
Source scaffolding started. APK build: NOT VERIFIED in this environment (Flutter/Android SDK not installed).
