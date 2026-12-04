# MiniOke Privacy Policy

**Last Updated:** December 2026

MiniOke ("the App") is a free, open-architecture karaoke and vocal pitch practice application. We respect your privacy and collect only the minimum data required for the features you choose to use.

## 1. Microphone & Audio Processing
- MiniOke requests microphone permission solely to perform **real-time vocal pitch detection** while you sing.
- Pitch detection runs **locally on your device** (Android, iOS, Web, or Desktop).
- MiniOke does **not** record, store, or transmit raw vocal audio files in offline/solo mode.
- In optional online ranked matches, only numerical pitch-frequency frames (Hz, timestamp, confidence) are submitted to your configured Supabase backend for anti-cheat score verification.

## 2. Offline / Local Data
- Favorites, singing score history, and mic latency calibration offsets are stored locally on your device using platform local storage (`SharedPreferences`).
- You can clear this data at any time by clearing the app's storage or uninstalling the app.

## 3. Optional Online Account Data
If you connect a Supabase project and create an account:
- Your email address, chosen username, display name, bio, region code, competitive rank/MMR, and match scores are stored in the configured Supabase database.
- You may request account deletion or sign out at any time.

## 4. Third-Party Services
- **YouTube Embedded Player**: When you use the Karaoke tab, videos are streamed directly through YouTube's official embedded player and subject to YouTube's Terms of Service and Google's Privacy Policy.

## 5. Contact
For privacy questions or data deletion requests, please contact the repository administrator or project owner hosting your MiniOke instance.
