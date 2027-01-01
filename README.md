# <img src="assets/branding/mascot-peekaboo.svg" alt="" width="48" > umDeutsch <img src="assets/branding/mascot-icon.png" alt="" width="48" >

_Switch your world to German._

umDeutsch is a German learning app for beginners. In a café lesson, for example, you read a short exchange, hear a drink order, then build a sentence you could use to order for yourself.

> After 997 days of learning German with Duolingo, I wanted to build a German-learning app centred on practical language proficiency, structured CEFR-aligned progression and gradual immersion.
>
> The app starts with A1 and is designed to progress through higher CEFR levels.

## Preview

<table align="center">
  <tr>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/8dc016ad-8576-4c5e-ad6f-fe002a3685db" width="100%" alt="splash-screen" /><br />
      splash-screen
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/02c23f75-77f6-47f7-9581-15866eb6c0d4" width="100%" alt="welcome-screen" /><br />
      welcome-screen
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/f537fd7b-f9e7-4205-9684-40549518ef3d" width="100%" alt="display-name" /><br />
      display-name
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/fe3e84a3-3777-4f7e-ae17-214e8eb778ef" width="100%" alt="home-loading" /><br />
      home-loading
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/7f31371d-c091-4275-bd1f-54155befa215" width="100%" alt="home-screen" /><br />
      home-screen
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/56393303-810b-435b-ab07-e28c0e6cb7f5" width="100%" alt="lesson-screen" /><br />
      lesson-screen
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/1a3c5db9-c38e-4d78-902d-2de09ba5e2d0" width="100%" alt="practice-screen" /><br />
      practice-screen
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/a427b5b4-dff4-4a36-86de-9e4cc987642a" width="100%" alt="words-screen" /><br />
      words-screen
    </td>
    <td align="center" width="33%">
      <img src="https://github.com/user-attachments/assets/ba8de784-7260-43b6-b557-17d2c6e10d6a" width="100%" alt="profile-screen" /><br />
      profile-screen
    </td>
  </tr>
</table>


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
