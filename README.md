# Dearly

![Dearly — A quote in every letter](docs/images/Dearly-Cover.png)

<p align="center">
  <a href="https://github.com/hebaalqadasi/CodeAlpha_RandomQuoteGenerator/releases/download/v1.0.0/Dearly-v1.0.0.apk">
    <img src="https://img.shields.io/badge/Download_APK-v1.0.0-67378C?style=for-the-badge&logo=android&logoColor=white" alt="Download APK">
  </a>
</p>

Dearly is an offline Flutter app that delivers **100 literary quotes** as illustrated letters. A sealed envelope floats into view, its flap opens in 3D, and a letter reveals a quote and its author. Tap **New Quote** to open another letter.

## App preview

![Design mockups showing the splash screen, sealed envelope, opening animation and revealed quote](docs/images/Dearly-Gallery.png)

## How it works

- **Offline reading.** The app bundles the [quote collection](assets/data/quotes.json), artwork and fonts. Reading requires no network connection or API key.
- **Random selection.** The [quote service](lib/features/quotes/services/quote_service.dart) handles shuffling separately from the screen and animation code.
- **Responsive artwork.** The animated splash uses different cloud layouts for portrait and landscape orientations.
- **Typography.** Cormorant Garamond and Lora ship with the app in regular and italic styles.

## Run locally

Install Flutter with Dart 3.8.1 or later in the 3.x series. Start an Android emulator or connect a device with USB debugging enabled.

```sh
git clone https://github.com/hebaalqadasi/CodeAlpha_RandomQuoteGenerator.git
cd CodeAlpha_RandomQuoteGenerator
flutter pub get
flutter run
```

## Project structure

| Path | Purpose |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Application entry point |
| [lib/core](lib/core/) | Theme, asset references, colors, fonts and responsive layout helpers |
| [lib/features/splash](lib/features/splash/) | Animated splash overlay |
| [lib/features/quotes](lib/features/quotes/) | Quote model, service, screen and animated letter widgets |
| [assets](assets/) | Local quote data, fonts, illustrations and launcher icons |
| [test](test/) | Quote service and widget tests |

## Quality checks

```sh
flutter analyze
flutter test
```

The [service tests](test/quote_service_test.dart) cover quote validation and collection integrity. The [widget tests](test/widget_test.dart) exercise the Flutter UI.

## Build an Android APK

```sh
flutter build apk --release
```

The generated APK is located at `build/app/outputs/flutter-apk/app-release.apk`.

## Credits

Developed by [Heba Al-Qadasi](https://github.com/hebaalqadasi) for the **CodeAlpha Application Development Internship** · Task 2 — Random Quote Generator.

Font licenses are included for [Cormorant Garamond](assets/fonts/CormorantGaramond/OFL.txt) and [Lora](assets/fonts/Lora/OFL.txt).
