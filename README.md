# Movies App

A Flutter app for discovering TV shows: browse an endless catalog, search it, open a show's details and keep a list of favorites. It was built as a Flutter final project.

## App idea
Log in, scroll through the TVmaze catalog (pagination loads more shows as you scroll), search by name, open a show to see its poster, premiere date, rating and summary, and save shows to your favorites. Favorites, the login session and the chosen theme are saved on the device.

> TVmaze returns TV shows, not theatrical movies. It is a real API that needs no API key. Only `lib/services/show_service.dart` talks to it, so it can be swapped for another API (for example TMDB) without touching the screens.

## Screenshots
<!-- Add 3-4 screenshots to a `screenshots/` folder and list them here, for example: -->
<!-- ![Login](screenshots/login.png) ![Home](screenshots/home.png) ![Details](screenshots/details.png) ![Favorites](screenshots/favorites.png) -->

## Packages used
| Package | Why |
|---|---|
| `go_router` | Navigation, passing data between screens, login route guard |
| `dio` | HTTP requests to the TVmaze API |
| `shared_preferences` | Favorites, login session and theme saved locally |
| `flutter_riverpod` | State management |
| `cached_network_image` | Caches posters on disk |
| `flutter_launcher_icons` (dev) | Generates the app icon |
| `flutter_lints` (dev) | Lint rules |

## State management: Riverpod
I used `flutter_riverpod`.

**How state flows**

```
Widget (ConsumerWidget) --ref.watch--> Provider --> Service (Dio) --> TVmaze API
        |                                  |
        +------ ref.read(...notifier) ----> Notifier ---> shared_preferences
```

- `sharedPreferencesProvider` holds the `SharedPreferences` instance, created in `main()` and injected with an override. Every other provider reads stored values from it.
- `showServiceProvider` (`Provider`) exposes the only class that calls Dio.
- `showsProvider` (`NotifierProvider<ShowsNotifier, ShowsState>`) owns the paginated list: items, next page, loading, error and "has more". The UI calls `loadMore()` near the end of the list and `refresh()` on pull-to-refresh.
- `searchQueryProvider` (`NotifierProvider`) holds the debounced search text. `searchResultsProvider` (`FutureProvider.family`) calls the API for that text.
- `showDetailsProvider` (`FutureProvider.family`) fetches a show by id, used when the details screen is opened without data (deep link).
- `favoritesProvider`, `authProvider` and `themeModeProvider` are `NotifierProvider`s that update their state and then write to `shared_preferences`.
- `isFavoriteProvider` is a `Provider.family` built with `select`, so a card rebuilds only when its own favorite status changes.
- `routerProvider` creates the `GoRouter` once. It listens to `authProvider` and uses `refreshListenable`, so the route guard re-runs when the user logs in or out.

**`ref.watch` vs `ref.read`:** `watch` is used inside `build` to rebuild when data changes; `read` is used in callbacks (button presses, scroll listeners) to call a notifier method once.

**Why some widgets are still `StatefulWidget`:** a widget that owns a `TextEditingController`, `ScrollController` or `GlobalKey<FormState>` needs a `State` to create and `dispose` them. That is the login screen, the search field and the home list. Everything else is a `ConsumerWidget` or `StatelessWidget`. Business logic (API calls, pagination, debounce, persistence) lives in the providers and the service, not in the widgets.

## Project structure
```
lib/
  main.dart            # loads SharedPreferences, starts the app
  app.dart             # GoRouter (with redirect guard) and MaterialApp
  theme/               # ThemeData: colors and text styles
  models/              # ShowModel (fromJson / toJson)
  services/            # ShowService: all Dio calls and DioException handling
  providers/           # Riverpod providers and notifiers
  screens/             # login, home, details, favorites
  widgets/             # reusable widgets (cards, poster, error view)
test/                  # unit and widget tests
```

## Requirements checklist
- 4 screens with `go_router`, data passed to details with `extra`, route guard with `redirect`: `lib/app.dart`
- Layouts: `Row`, `Column`, `Stack` (favorite button over the poster), `ListView.builder`, `GridView` (favorites)
- Form with `Form`, `TextFormField` and `GlobalKey<FormState>` and error messages: login screen
- `dio` in a service, `fromJson`, loading / error / empty states, retry button, `DioException` handling (no internet vs. server error), pagination: `lib/services`, `lib/providers/shows_provider.dart`
- `shared_preferences`: favorites, login session and theme
- `ThemeData` for colors and text styles (light and dark): `lib/theme/app_theme.dart`
- `Image.asset` with assets registered in `pubspec.yaml`
- Extras: dark mode toggle, pull-to-refresh, `Hero` animation, debounced search, unit and widget tests

## Setup and run
The `android/` and `ios/` folders are not in the repo. Generate them once:

- macOS / Linux: `bash setup.sh`
- Windows (PowerShell): `.\setup.ps1`

The script runs `flutter create .`, adds the `INTERNET` permission to the main Android manifest (needed for release builds), creates the launcher icons and runs `flutter pub get`.

```bash
flutter run
flutter analyze
flutter test
flutter build apk --release   # output: build/app/outputs/flutter-apk/app-release.apk
```


## App Screenshots

### Login Screen
creenshot_20261220_192620.jpg


### Home Screen
screenshots/home.png ← Screenshot_20261220_192645.jpg


### Details Screen
screenshots/details.png ← Screenshot_20261220_192649.jpg

### Favorites Screen
screenshots/favorites.png ← Screenshot_20261220_192656.jpg


