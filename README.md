# App Lab Challenges

Flutter marketplace using DummyJSON. Includes public catalog, search, categories, pagination, local SWR cache, simulated cart and JWT login.

## Setup

Run flutter pub get, flutter analyze, flutter test and flutter run. Demo credentials can be obtained from https://dummyjson.com/users.

## Build

flutter build apk --release --dart-define=APP_ENV=prod

## CI

[![Flutter CI](https://github.com/JM-CHEMA/app_lab_challenges/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/JM-CHEMA/app_lab_challenges/actions/workflows/flutter_ci.yml)

The cart is simulated. Tests and builds must be verified locally.
