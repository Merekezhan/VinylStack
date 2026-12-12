# 💿 VinylStack

**Collect. Listen. Remember.**

VinylStack is a Flutter mobile application for vinyl collectors and music lovers. It combines music discovery, personal record collection management, listening history and music statistics.

## Student Information

- **Student:** Zhandarbek Mereke
- **Student ID:** 23B030354
- **Course:** Mobile Development
- **Project:** Lab 2 & Final Project

## Live Demo

https://vinylstack-mereke.netlify.app

Demo credentials:
- Email: demo@vinylstack.com
- Password: vinyl123

## Main Features

| Feature | Description |
|---|---|
| Discover | Search real albums and artists using MusicBrainz |
| Collection | Create, view, update and delete vinyl records |
| Wishlist | Manage records you want to purchase |
| Vinyl Roulette | Randomly select a record from your collection |
| Listening Diary | Record listening sessions, moods and personal notes |
| Music Statistics | View collection statistics and listening habits |
| Profile | Customize your name, profile photo and theme |
| Authentication | Demo login, secure token storage and logout |
| Offline Mode | Access previously cached catalogue results |
| Album Artwork | Automatic album artwork lookup using iTunes |
| Vinyl Radio | Local audio playback during vinyl roulette |

## Quality Assurance

- Automated tests: 129 passed, 0 failed
- Test execution time: 7 seconds
- Flutter Analyze: No issues found
- Layer Checker: Passed
- Test command: flutter test --concurrency=8

## Android Release Builds

| Artifact | Size |
|---|---:|
| Universal APK | 62.43 MB |
| Android App Bundle | 60.72 MB |
| ARM64 APK | 25.64 MB |
| ARM32 APK | 23.04 MB |
| x86_64 APK | 27.11 MB |
| Debug Symbols | 3.05 MB |

Release signing, ABI splitting and Dart obfuscation
have been configured.

## Deployment

- Web hosting: Netlify
- HTTPS: Enabled
- Source control: GitHub

## Screenshots

| Discover | Collection |
|---|---|
| ![Discover](docs/15_android_discover.png) | ![Collection](docs/16_android_collection.png) |

| Vinyl Roulette | Listening Diary |
|---|---|
| ![Roulette](docs/17_android_roulette.png) | ![Diary](docs/18_android_diary.png) |

| Statistics | Dark Mode |
|---|---|
| ![Statistics](docs/19_android_statistics.png) | ![Dark Mode](docs/21_android_dark_mode.png) |

## Technology Stack

- Flutter and Dart
- Provider and ChangeNotifier
- REST API and JSON
- MusicBrainz API
- MockAPI
- Flutter Secure Storage
- SharedPreferences
- Local file caching
- Git and GitHub
- iTunes Search API
- Audioplayers
- Flutter SVG

## Architecture

The application uses a feature-based layered architecture.

```text
lib/
├── core/
│   ├── api/
│   ├── navigation/
│   ├── storage/
│   ├── theme/
│   └── widgets/
└── features/
    ├── auth/
    ├── catalogue/
    ├── collection/
    ├── diary/
    ├── roulette/
    ├── settings/
    └── statistics/
```

Data flow:

```text
UI → ChangeNotifier → Repository → ApiClient → REST API
```

Repositories separate data access from presentation. Fake repositories support deterministic testing and offline demonstrations.

## API Resources

### Public Catalogue

MusicBrainz: https://musicbrainz.org/ws/2/

Used for album search, artist information and release metadata.

### Collection Backend

MockAPI: https://6b17fa08130972d84bdcdca5.mockapi.io/api/v1/

Resource: `/albums`

Supports GET, POST, PUT and DELETE operations.

### Album Artwork

Cover Art Archive: https://coverartarchive.org/

Unavailable images are replaced with custom vinyl placeholders.

## Getting Started

Clone the repository:

```bash
git clone https://github.com/Merekezhan/VinylStack.git
cd VinylStack
flutter pub get
```

### Run with real APIs

```bash
flutter run --dart-define-from-file=env/prod.json
```

### Run in offline demonstration mode

```bash
flutter run --dart-define=USE_FAKES=true
```

### Demo Account

- Email: demo@vinylstack.com
- Password: vinyl123

Authentication is implemented as a local educational demonstration, not a production authentication service.

## Offline Behavior

The catalogue stores successful API responses in persistent local storage. When the connection is unavailable, previously saved results are displayed with a stale data banner.

Collection modifications require server confirmation. Failed operations do not produce false success messages.

## Error Handling

The application uses a sealed ApiException hierarchy:

- NoConnectionException
- UnauthorizedException
- NotFoundException
- ClientException
- ServerException
- BadResponseException

An exhaustive switch provides consistent error presentation. JSON validation identifies incorrect field types.

## Testing

```bash
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
bash tool/check_layers.sh

## Test Results

- Total automated tests: 129
- Passed: 129
- Failed: 0
- Latest execution time: 11 seconds
- Best recorded execution time: 8 seconds
- Flutter Analyze: No issues found
- Layer Checker: Passed

Test command:

`flutter test --concurrency=8`
```

Tests cover models, repositories, state management, authentication, navigation, caching and error handling.

## Documentation

- [Team Information](TEAM.md)
- [Project Proposal](PROPOSAL.md)
- [Design Documentation](docs/design.md)
- [Technical Decisions](docs/decisions.md)
- [Package Documentation](docs/packages.md)
- [Debugging Trace](docs/trace.md)
- [Changelog](CHANGELOG.md)

## Known Limitations

- Album artwork availability depends on the external Cover Art Archive service.
- Collection modifications require an internet connection in real API mode.
- Authentication and the CRUD backend are intended for educational demonstration.

## Release and Demo

Final signed APK, release notes and demonstration video will be attached to the final GitHub release.

## Final Release — v1.1.0

- Improved automated test coverage.
- iTunes API and artwork cache tests.
- 139 automated tests.
- Signed Android APK.
- HTTPS web deployment.

Live Demo:
https://vinylstack-mereke.netlify.app

GitHub Releases:
https://github.com/Merekezhan/VinylStack/releases

## Demo Video

[Watch VinylStack Demo Video](https://drive.google.com/file/d/1ckv9gg4qdhVy8YW9HB0sASG0rvz_gxbw/view?usp=sharing)

## Acknowledgements

MusicBrainz and Cover Art Archive provide music metadata and album artwork.

VinylStack was developed as an educational project for the Mobile Development course.