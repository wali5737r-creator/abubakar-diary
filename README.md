# Abubakar Diary

A personal poetry diary for Android with a book feel — opening the app
is opening a diary: a deep-green leather cover with a gold frame, then
cream-paper pages with your ashaar written on them.

**Fully offline.** No account, no internet, no server. Everything is
stored on the phone itself. The app does not even ask for the INTERNET
permission.

## Features

- Write, edit and delete ashaar (delete always asks first)
- Categories ("Abwab" — book chapters): create your own, delete them,
  filter the diary by chapter; deleting a chapter keeps its ashaar
- Word search across sher text and poet names
- Favorite star + a "Pasandeeda" (favorites) view
- Optional poet name on every sher
- Date saved automatically and shown on every card
- One-tap Copy and Share on every sher
- Backup: export the whole diary as one `.txt` file and share/save it
- Dark mode ("night" book theme), remembered between launches
- Urdu sher render right-to-left in the bundled Nastaliq font

## Building

The APK is built by GitHub Actions (the workflow is added separately,
mirroring the owner's Test Mindset repo):

1. CI backs up `AndroidManifest.xml`, `MainActivity.kt` and `res/`,
   regenerates the platform scaffolding with
   `flutter create --org com.muhammad --project-name abubakar_diary`,
   restores the backups, and rewrites the generated package
   `com.muhammad.abubakar_diary` to `com.muhammad.abubakardiary`.
2. `flutter build apk --release` (debug-signed by Gradle).
3. The APK is re-signed with the owner's stable release keystore
   (PKCS12, kept in CI secrets) using apksigner, so updates install
   over older versions.

Package: `com.muhammad.abubakardiary` · Dart package: `abubakar_diary`
