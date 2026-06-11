# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] — 2026-02-19

### Added
- Phone OTP registration + password-based login flow
- 5-screen onboarding with widget guide and photo proof tutorial
- Multi-step reminder creation with scheduled send & deadlines
- Photo proof & video proof capture
- Buzz/Nudge system (3 levels: gentle, normal, urgent)
- Friend Connect via QR invite codes
- Friend Profile with bilateral friendship logic
- Home Screen Widget payload support (Android/iOS)
- Widget customization & seasonal icon themes
- Streaks & "Unlock Gift" gamification
- Notification inbox with Buzz & Urgent Buzz screens
- Task Cards with Tinder-style swipe UI
- Completion History screen
- Premium features with Google Play receipt validation
- Comprehensive Firestore security rules with security audit fixes
- Cloud Functions for streak management, buzz notifications, deadline reminders
- Token-based design system (Pink-Rose theme, Quicksand font)

### Security
- Field-level Firestore access control
- Rate limiting on Cloud Functions (60s window, 5 attempts/min)
- Purchase token replay protection
- Server-side text sanitization for notifications
- Invite code validation (8-char alphanumeric)
- `updateUserFields()` blocklist to prevent privilege escalation

### Fixed
- Sign-in button disabled after Flutter upgrade (password validation)
- Build errors in `edit_profile_screen.dart` and `profile_screen.dart`
- Hardcoded Vietnamese string in release readiness
- Cloud Function deadline reminder Firestore index issue
