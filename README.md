# Recipe Explorer

Recipe Explorer is a Flutter app for discovering meals with recipe data from
[TheMealDB](https://www.themealdb.com/). It provides a category-based home
screen, recipe search, meal lists, and an About screen.

## Features

- Browse meal categories from TheMealDB.
- Search recipes by name, with quick suggestions and debounced search requests.
- Browse meals by category or cuisine area.
- View loading, empty, and recoverable error states while data is fetched.
- Open meal details from search results and meal lists.
- View the app and student information on the About screen.

The app requires an internet connection to retrieve recipe data.

## Requirements

- Flutter SDK
- Dart SDK `^3.13.3` (see `pubspec.yaml`)

## Run the app

From the project root, fetch dependencies and start the Flutter app:

```sh
flutter pub get
flutter run
```

## Validate changes

```sh
flutter analyze
flutter test
```

## Recipe data

The app communicates with TheMealDB through `lib/services/meal_api.dart`.
It uses the API to retrieve categories, search meals, filter meals by
category or cuisine area, and load meal information. The API service uses a
15-second request timeout and reports network/API errors to the UI.

## Project layout

- `lib/main.dart` — app entry point and top-level app configuration.
- `lib/screens/` — home, search, meal-list, loading, and About screens.
- `lib/services/meal_api.dart` — TheMealDB HTTP requests and response parsing.
- `lib/models/` — category and meal data models.
- `lib/config/app_info.dart` — app title, version, and About-screen details.
- `assets/images/` — app image assets.
