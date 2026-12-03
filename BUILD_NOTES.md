# Abubakar Diary — Build Notes

Notes for whoever builds/maintains this app next (Glint or the owner).
The web version of this diary (a Muse web app) came first; this is the
installable Android version of the same diary, with the same features
and a book design the owner asked for explicitly.

## Structure map

```
pubspec.yaml                     deps: shared_preferences, share_plus,
                                 path_provider. Bundles the Nastaliq
                                 font (assets/fonts/) as family
                                 "Nastaliq".
lib/
  main.dart                      App root + CoverScreen: the closed
                                 book (deep-green leather, gold double
                                 frame, Nastaliq title, "Diary Kholein
                                 — Open" button) that pushes the diary.
  theme.dart                     BookColors palette, light (paper) and
                                 dark (night) themes, Urdu-script
                                 detection + RTL helpers, PaperBackground
                                 (ruled lines + margin line painter).
  models.dart                    DiaryEntry + DiaryCategory, JSON
                                 (de)serialisation. categoryId is
                                 nullable: null = "Baghair Bab".
  store.dart                     DiaryStore (ChangeNotifier): all
                                 state + SharedPreferences persistence,
                                 category delete keeps entries, backup
                                 text builder, hand-rolled date format
                                 (no intl dependency).
  screens/
    home_screen.dart             The diary pages: search field,
                                 chapter chips (Sab / Pasandeeda /
                                 categories / + Naya Bab), favorites
                                 filter, entry list, categories
                                 manager dialog, backup export
                                 (temp .txt via path_provider, shared
                                 with share_plus), dark-mode toggle.
    entry_editor.dart            Add/edit one sher: multiline Nastaliq
                                 field that flips RTL with the script
                                 being typed, poet field, category
                                 ChoiceChips (no dropdown — its value
                                 API keeps changing across Flutter
                                 versions), favorite switch.
  widgets/
    entry_card.dart              One sher as a diary card: Nastaliq
                                 text (RTL-aware), poet, dates, Bab
                                 badge, star/copy/share/edit/delete row.
                                 Delete asks for confirmation.
android/                         Minimal Flutter template skeleton
                                 (applicationId com.muhammad.abubakardiary,
                                 label "Abubakar Diary", NO internet
                                 permission, minSdk 23, release =
                                 debug signing; CI re-signs).
```

## Storage keys (never rename — user data lives under them)

- `diary_entries_v1` — JSON list of entries
  (id, text, poet, categoryId, favorite, createdAt, updatedAt)
- `diary_categories_v1` — JSON list of categories (id, name)
- `diary_dark_mode` — bool

The diary starts EMPTY on purpose: no seed entries, no seed
categories. The owner makes his own Abwab.

## Design decisions

- **Book first.** The cover is a real screen, not a splash: the owner
  asked that opening the app feel like opening a book. Inside, the
  list sits on ruled cream paper (custom painter: faint lines + a
  margin line) and entries are ivory cards with a thin gold edge.
  Dark mode keeps the same book at night — warm browns, not grey.
- **Categories are "Abwab" (chapters)** in the UI; the data layer
  just calls them categories.
- **No GetX, no state package.** One ChangeNotifier store +
  AnimatedBuilder is enough for a single-user offline diary.
- **Nastaliq metrics.** The bundled Noto Nastaliq Urdu has very tall
  line metrics; entry text deliberately sets no explicit `height`
  (a multiplier can clip the script). Urdu text renders through the
  bundled font; Latin text in the same font falls back gracefully.
- **share_plus 13 API** (`SharePlus.instance.share(ShareParams(...))`),
  same as Test Mindset. Backup shares a real `.txt` file (written to
  the temp dir via path_provider) instead of plain text, because the
  owner saves backups to his phone.
- **Launcher icon** is generated (PIL): deep-green rounded square,
  gold double frame, cream open book, maroon bookmark. All five
  mipmap densities are committed under `android/app/src/main/res/`.

## CI contract (the workflow mirrors Test Mindset's build.yml)

The workflow file itself is added separately (the gh token lacks the
`workflow` scope; it goes in through the GitHub web UI, as with the
owner's other repos). For that flow to work, this repo commits exactly
what the workflow backs up before running `flutter create`:

- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/muhammad/abubakardiary/MainActivity.kt`
- `android/app/src/main/res/` (styles, launch backgrounds, icons)

The workflow then runs
`flutter create --org com.muhammad --project-name abubakar_diary --platforms android,web .`,
restores the backups, and seds the generated package
`com.muhammad.abubakar_diary` → `com.muhammad.abubakardiary` in the
gradle files. Secrets it needs (same names as Test Mindset):
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` — from the PKCS12
keystore kept OUTSIDE this repo
(`~/workspace/abubakar-diary-signing/`, alias `abubakardiary`).

## Honest limits

- No local Flutter SDK on the writing machine: the Dart code was
  hand-checked (imports, null safety, Flutter 3.50 APIs — theme data
  classes mirror Test Mindset's working main.dart) and the first CI
  build is the compile proof, same as the owner's other apps.
- Data lives only on the phone (shared_preferences). Uninstalling
  the app deletes the diary — that is what the Backup export is for.
