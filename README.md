# MiniOke

MiniOke is an original Flutter karaoke-discovery starter inspired by the broad
idea of singing along to a song catalog. It does not include StarMaker branding,
screens, or media. The starter has a searchable catalog, genre filters, locally
saved favorites, and a song-details screen. Its Karaoke tab searches Filipino
and OPM karaoke videos on YouTube and plays them through YouTube's embedded
player.

## Database ownership

The database is **not hosted under someone else's account**. Create a Supabase
project while signed in to your own Supabase account; you will own and control
its database, keys, billing, and data. Supabase's free plan provides a hosted
Postgres database subject to its current usage limits. No project credentials
are included in this repository.

1. Create a project in your own Supabase account.
2. Apply the migrations in `supabase/migrations/` in filename order. If you
   use the Supabase CLI, run `supabase db push` after linking this project.
3. Copy the project's **Project URL** and **publishable key** from its API
   settings. Never put a `service_role` key in a mobile app.
4. Install Flutter, then run:

   ```powershell
   flutter pub get
   flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

Without those two build-time values, MiniOke runs with its built-in sample
catalog. With them, it reads songs from your Supabase database. Public clients
can only read the catalog; manage song rows from your own Supabase dashboard.

## Filipino/OPM karaoke search

The **Karaoke** tab searches YouTube for Filipino/OPM karaoke videos and plays
them using YouTube's embedded player. YouTube search is tuned for the
Philippines and Filipino language; search relevance does not guarantee every
result is an OPM song or that an upload is authorized. Review the uploader and
rights for videos you use. Playback, captions, ads, and availability are
controlled by YouTube and the uploader.

To enable search:

1. In [Google Cloud Console](https://console.cloud.google.com/), create or select
   a project and enable **YouTube Data API v3**.
2. Create an API key. Restrict it to YouTube Data API v3 and to your app where
   possible. The key is included in the client build, so it is not a secret;
   API restrictions help protect its quota.
3. Run MiniOke with the key:

   ```powershell
   flutter run -d chrome --web-port=5353 --dart-define="YOUTUBE_API_KEY=YOUR_API_KEY"
   ```

   If you restrict the key by website referrer, allow
   `http://localhost:5353/*` for this local Chrome run.

You can combine this with the optional Supabase values by adding both
`--dart-define` arguments to the same `flutter run` command. Searching the
YouTube Data API consumes the project's quota. MiniOke embeds YouTube videos;
it does not download, extract, or bundle them. This integration is a personal
prototype, not a commercial karaoke music license.

If search reports that requests are blocked, verify YouTube Data API v3 is
enabled in the currently selected Google Cloud project, that this is the same
project that owns the API key, and that the key allows **YouTube Data API v3**
under **API restrictions**. For a Chrome run, choose **Websites** under
**Application restrictions** and allow the exact localhost origin and port
used by Flutter. Use the fixed `--web-port=5353` above so the port remains
consistent. Save changes, wait a few minutes, then stop and rerun Flutter with
the key. The app's error screen links directly to the API library and key
settings. A quota error means the project's YouTube Data API quota has been
exhausted. The app also offers a direct YouTube website search as a fallback
when API access is unavailable.

## Run and test

Install the Flutter SDK and an Android SDK (or another Flutter target), then:

```powershell
flutter pub get
flutter analyze
flutter test
```

Build a locally installable Android APK with:

```powershell
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. This
build uses the release keystore configured by `android/key.properties` when that
file is present. Protect that keystore and its passwords; builds without your
release key are for local testing only and must not be published.
To include YouTube search in the APK, pass the API key at build time:

```powershell
flutter build apk --release --dart-define="YOUTUBE_API_KEY=YOUR_API_KEY"
```

The sample catalog is original placeholder data. Replace it with songs and
artwork you own or are licensed to distribute. MiniOke does not provide direct
audio hosting, synchronized licensed lyrics, saved vocal recordings, or a
commercial karaoke license. Microphone pitch detection is used during a
singing session, but ranked scoring is not production-ready; see
[`supabase/SETUP.md`](./supabase/SETUP.md) before deploying any backend feature.

## Supplied karaoke archive

The separately supplied `Alpha 2 12-2024.zip` was inspected as a possible song
source. It contains 87 `.HMC` files in `USB_Auth/SONGFILES/` and byte-identical
copies of those same files in `USB_Auth/SONGFILES_4K/`. The file headers expose
song titles and artist names, but the files use a nonstandard format and have
not been verified as directly playable audio or lyrics. The archive also
contains two 24 KB database files that are not plain SQLite databases.

MiniOke cannot import or play these files: it currently loads catalog metadata
from Supabase or its built-in sample data. YouTube embedded playback is separate
from this archive and does not play or convert its files.
The archive is not bundled with this project. Before converting, importing, or
distributing any of its contents, verify the format and that you have the
necessary rights to use them.

The Android application ID is `com.minioke.app`. Verify its availability and
that you control the identifier before publishing. Configure release signing
with your own key before publishing.
