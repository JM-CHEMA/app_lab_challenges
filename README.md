# Market Lab

[![Flutter CI](https://github.com/JM-CHEMA/app_lab_challenges/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/JM-CHEMA/app_lab_challenges/actions/workflows/flutter_ci.yml)

Market Lab is a Flutter marketplace demo backed by DummyJSON. It combines a searchable product catalog, JWT sign-in, and local caching so previously loaded products can stay available when a request fails. **Purchases are simulated. Checkout does not process payments or place orders.**

## Features

- Browse a paginated catalog, filter by category, search with a 450 ms debounce, and open product details.
- Pull to refresh products and categories. The catalog shows loading, empty, error, and offline feedback as appropriate.
- Add products to a session-scoped cart, adjust quantities, review the total, and confirm a simulated purchase.
- Sign in with a DummyJSON demo account, view the current profile, and sign out.
- Use the light or dark theme with a locally saved preference.

## Technology and architecture

Market Lab uses Flutter, Dart, and Material widgets. `provider` exposes the catalog state through `ChangeNotifier`, `http` handles API requests, `shared_preferences` stores public catalog responses and the theme preference, and `flutter_secure_storage` stores session data. The project uses `flutter_test` for tests and `flutter_lints` for static analysis.

```text
lib/
  main.dart           App entry point
  app_theme.dart      Light and dark themes
  theme_settings.dart Theme preference
  config/             Compile-time environment settings
  models/             Product data model
  providers/          Catalog and session-scoped cart state
  screens/            Catalog, product detail, cart, and account UI
  services/           DummyJSON requests and local storage
  widgets/            Shared UI components
assets/               Images and Inter fonts
android/              Android build and signing configuration
test/                 Product model, product card, and cache tests
.github/workflows/    GitHub Actions workflow
```

`CatalogScreen` owns the lifecycle of `CatalogProvider`. The provider handles search, filters, pagination, cached responses, and cart state. The screen handles presentation and navigation. The provider uses `CatalogService` for requests and `CacheService` for local catalog storage. Signing out removes the catalog screen and discards its in-memory cart.

## DummyJSON API

The default API base URL is `https://dummyjson.com`. Catalog requests use public endpoints. Product requests use `limit=20` with `skip` as the pagination offset.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| POST | `/auth/login` | Exchange a username and password for a JWT access token. |
| GET | `/auth/me` | Retrieve the profile with a Bearer access token. |
| GET | `/products` | List products by page. |
| GET | `/products/search` | Search products using the `q` query parameter. |
| GET | `/products/category/{slug}` | List products in a category. |
| GET | `/products/category-list` | Retrieve category slugs. |

### JWT and secure storage

`AuthService` requests a 60-minute access token and stores it in platform-backed secure storage. It checks the token's expiration locally before requesting the current profile. After a successful profile request, it stores a copy of the profile in secure storage. If the profile request times out or fails with an HTTP client exception, the app can restore that profile while the token is still valid. An expired token, a 401 from the profile endpoint, or sign-out clears the stored session.

### Stale-while-revalidate cache

Products are cached by category, search query, and pagination offset. Categories are cached separately. The provider displays matching cached data first, then requests fresh data and updates the cache and the last-updated timestamp on success. If a request fails while products are available, the catalog keeps them visible with an offline notice. If no products are available, the catalog offers a retry. Pull to refresh revalidates products and categories.

## Installation and local development

Install Git, a Flutter SDK that satisfies the Dart constraint (`^3.13.7`), Java 17, and the Android SDK. Use an Android emulator or a connected device to run the app. CI uses Flutter 3.47.8.

```sh
git clone https://github.com/JM-CHEMA/app_lab_challenges.git
cd app_lab_challenges
flutter pub get
flutter devices
flutter run
```

Use a demo account from the [DummyJSON users dataset](https://dummyjson.com/users) to sign in.

### Compile-time environments

Pass configuration with `--dart-define` when running or building the app.

| Variable | Default | Purpose |
| --- | --- | --- |
| `APP_ENV` | `dev` | Environment label. CI passes `prod` for the release APK. |
| `API_BASE_URL` | `https://dummyjson.com` | Base URL for catalog and authentication requests. |

```sh
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://dummyjson.com
```

Set `API_BASE_URL` explicitly to use a different compatible backend. Changing `APP_ENV` alone keeps the default API URL.

## Analysis and tests

Run these commands from the repository root after installing dependencies.

```sh
flutter analyze
flutter test
```

## Production-mode Android APK

```sh
flutter build apk --release --dart-define=APP_ENV=prod
```

The output is `build/app/outputs/flutter-apk/app-release.apk`. The current Gradle release configuration uses the debug signing key. Configure release signing before distributing the app to production users.

## Continuous integration

The GitHub Actions workflow in [`.github/workflows/flutter_ci.yml`](.github/workflows/flutter_ci.yml) runs on pushes to `main` and pull requests targeting `main`. On Ubuntu, it sets up Java 17 and Flutter 3.47.8, installs dependencies, runs analysis and tests, and builds the release APK with `APP_ENV=prod`. It uploads the APK as the `app-release-apk` workflow artifact.
