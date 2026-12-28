# umDeutsch

_Switch your world to German._

umDeutsch is a German learning app for beginners. In a café lesson, for example, you read a short exchange, hear a drink order, then build a sentence you could use to order for yourself.

> After 997 days of learning German with Duolingo, I wanted to build a German-learning app centred on practical language proficiency, structured CEFR-aligned progression and gradual immersion.
>
> The app starts with A1 and is designed to progress through higher CEFR levels.

## How learning works

| Destination | What you can do                                                                                                     |
| ----------- | ------------------------------------------------------------------------------------------------------------------- |
| Home        | Start the next lesson, resume, or revisit a completed lesson. Open the shared streak from the flame.                |
| Practice    | Review missed questions, practise vocabulary, read in either language, translate short texts, or try a mixed round. |
| Words       | Search words you’ve learned, check their meanings, and hear German pronunciation.                                   |
| Profile     | See progress and change the interface language in Settings. Look for the parrot in the navigation bar.              |

Lessons and Practice share four exercise types: multiple choice, typed response, listening, and sentence building. Missed questions return at the end. You correct them before finishing, while your score records how you did on the first try.

After your **third distinct lesson**, the interface switches to German once. Hold a label to reveal its English meaning. To switch back, tap the parrot and follow **Profil → Einstellungen → Sprache → English**.

## Usage

umDeutsch currently targets Android. Install Flutter and the Android SDK. The app requires internet access but no account.

From the project root, run `flutter doctor` to check your setup. If the `android/` directory is missing, regenerate the platform scaffolding using either command:

```sh
# Generate the default platform scaffolding
flutter create .

# Alternatively, generate Android only
flutter create --platforms=android .
```

Install dependencies:

```sh
flutter pub get
```

### Regenerate the app icon and splash screen

The Android launcher icon and startup splash screen are generated from the configured images and settings in `pubspec.yaml`. After `flutter pub get`, run these commands during setup if the generated native resources are missing, or whenever you change the source artwork or settings:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The generated Android resources are committed, so you do not need to run these commands on every checkout or before every `flutter run` or build. `flutter run` and `flutter build apk --release` use the existing resources and do not regenerate them automatically.

### Run on a connected phone

Enable Developer options and USB debugging on your Android phone, connect it via USB and accept the debugging prompt.

```sh
flutter devices
flutter run -d <device-id>
```

Use the device ID shown by `flutter devices`.

### Build an APK

```sh
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. Transfer it to your phone and install it, or install it directly on the connected device:

```sh
flutter install -d <device-id>
```
