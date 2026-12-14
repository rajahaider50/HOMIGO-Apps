# Homigo Task List (live)

## Now (in progress)
- [x] APK build issue fixed + green GitHub build (run 49266800833) — NOT device-verified
- [x] Launcher icons regenerated with safe adaptive padding (reduce green broken edges) — pushed, needs rebuilt APK + device verify
- [ ] Watch new APK build after icon fix
- [ ] OTP diagnosis/fix (real gateway connected; improve app errors/UX; confirm real number flow)

## Mobile Apps (must complete before “100% complete” claim)
- [ ] Patient: full P1-P12 PDF parity (onboarding/legal consent, profile fields, family CRUD, CNIC/doc upload, premium camera filter, search/filters, booking rules, reschedule/cancel, notifications, rating/review, chat UI placeholder clearly marked, settings/delete account, EN/UR)
- [ ] Professional: full D1-D9 PDF parity (full registration fields, role/specialty multi-role, docs/license/CNIC upload, verification status, dashboard stats, appointment actions, availability, profile)
- [ ] Native features: image picker/compression <=500KB, EXIF strip, reminders, dialer/share/calendar, permissions
- [ ] Real device E2E test (install/open/login OTP/profile/booking/status/admin sync) — NOT VERIFIED

## Backend/Admin
- [ ] Confirm WhatsApp OTP live with real WhatsApp number (gateway returned 404 for fake number test)
- [ ] Add email OTP option (EmailJS) + 2 templates (verification/reset) with backend support
- [ ] Admin panel: update patients/professionals/docs views and add-user/pro add flows for new fields
- [ ] Google sign-in / Google system integration (scope to clarify) 

## Firebase
- [x] Firebase CLI installed (15.39.0)
- [ ] Firebase MCP server config (needs service account JSON for project homigo-care-production; owner to provide path/content)

## Windows Desktop (after mobile completion/stability)
- [ ] Tauri Admin desktop source + build + installer (Windows toolchain required)
- [ ] Flutter Windows Patient/Professional + installers (Windows toolchain required)
- [ ] NOT POSSIBLE to produce verified EXE/MSI in this Linux environment; need Windows runner/machine

## Rules
- No fake “working” claim without verification.
- No secrets in chat/logs.
