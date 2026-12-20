# Monolith

Monolith is a Flutter news reader powered by [The Guardian Open Platform](https://open-platform.theguardian.com/). Browse headlines, search across sections, and read full articles without leaving the app.

## Screenshots

| Home | Search |
| :---: | :---: |
| [![Home with a featured story and breaking news](docs/screenshots/home.png)](docs/screenshots/home.png) | [![Discover with search results and topic tabs](docs/screenshots/search.png)](docs/screenshots/search.png) |
| **Article** | **Profile** |
| [![Article reader with a bookmark button](docs/screenshots/article.png)](docs/screenshots/article.png) | [![Reader profile with library and topic preferences](docs/screenshots/profile.png)](docs/screenshots/profile.png) |

## Reading with Monolith

- **Home** shows the latest headlines and recommends stories from the section you open most often during the current session.
- **Search** finds articles by keyword and section. Choose preferred topics in Profile, then open **My topics** in Search to browse them together.
- **Article** lets you read a story and bookmark it for later. Adjust the article text size in Profile.
- **Profile** keeps saved stories and the last 50 distinct articles you opened. You can pause or clear history, edit your local profile, and switch between light and dark mode.

Your profile, library, and preferences stay on the device. No account is required. Fetching headlines and searching require an internet connection.

## Run locally

1. Install [Flutter](https://docs.flutter.dev/get-started/install) with Dart 3.14.2 or a compatible later 3.x version. Start an emulator or connect a device.
2. Get a [Guardian developer key](https://open-platform.theguardian.com/access/).
3. Create `env.json` in the project root, alongside `pubspec.yaml`.

   ```json
   {
     "GUARDIAN_API_KEY": "your-developer-key"
   }
   ```

4. From the project root, run the following commands.

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```

Git ignores `env.json`. Restart the app with the same command after changing the key.

## Project structure

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | Initializes local storage, providers, and the app theme |
| `lib/news_navigation.dart` | Manages the Home, Search, and Profile tabs |
| `lib/home/`, `lib/search/`, `lib/article/`, `lib/profile/` | Screens and reusable article lists |
| `lib/services/news_service.dart` | Sends search and section requests to The Guardian |
| `lib/model/article_model.dart` | Converts article data between JSON and Dart objects |
| `lib/provider/` | Manages news, recommendations, reader data, and theme settings |
| `lib/theme/` | Defines the light and dark themes |

## Checks

```sh
flutter analyze
flutter test
```

The tests use sample articles and in-memory preferences, so they run without a Guardian key.
