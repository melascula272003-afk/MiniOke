# Release checklist (v2)

Phase 10 readiness. Items marked **[external]** need credentials, a device, a
Mac, or a business decision.

## Versioning
- [ ] Bump `version:` in `pubspec.yaml` (currently `1.0.0+1`; the v2 branch is
      documented as 2.0.0 in the changelog).
- [ ] Update `CHANGELOG.md`.
- [ ] Tag the release after the final commit.

## Branding
- [ ] Generate launcher icons from `assets/icons/app_icon.svg` for Android,
      iOS and web (`flutter_launcher_icons` or manual).
- [ ] Set the splash/launch screen (Android `launch_background.xml`, iOS
      `LaunchScreen.storyboard`, web `index.html`).
- [ ] Replace the default Flutter app icons currently checked in.

## Build & signing **[external]**
- [ ] Create/rotate the upload keystore (`scripts/setup_keystore.ps1`).
- [ ] Configure `android/key.properties` locally or the CI secrets
      (`PLAY_STORE_KEYSTORE_BASE64`, passwords, alias).
- [ ] Build a signed AAB and APK and install on a real device.
- [ ] iOS archive with an Apple Developer account on macOS.

## Content & legal **[external]**
- [ ] Resolve rights for the existing 16 songs or keep them practice-only and
      marked `unverified`.
- [ ] Reach the licensed catalog target; every track has license metadata and
      attribution.
- [ ] Credits screen shows every CC attribution (Licenses page exists).
- [ ] Review privacy policy and terms for downloads, recordings, analytics and
      user imports.
- [ ] Decide the license policy for CC BY-NC / BY-ND content.

## Store listing **[external]**
- [ ] Short/full description, screenshots, feature graphic, promo video.
- [ ] Content rating questionnaire, data-safety form, privacy policy URL.
- [ ] Internal → closed → production tracks.

## QA
- [ ] `flutter analyze` clean, `flutter test` green, web build succeeds.
- [ ] `docs/QA.md` manual checklist on Android (and iOS/web where available).
- [ ] Airplane-mode end-to-end test.
- [ ] Performance targets measured against the Phase 0 baseline.

## Deployment
- [ ] Supabase migrations applied to a staging project and verified.
- [ ] Edge Functions deployed only after `supabase/SETUP.md` blockers are fixed.
- [ ] Web deployed to GitHub Pages/Vercel.
- [ ] Play Console upload and staged rollout.
