# StockWise

Stock tracking and reorder signals. A standalone Flutter + Python portfolio demonstration, using fictional sample data. No paid AI service is required.

## Implemented flows

- Dashboard metrics and current status breakdown.
- Searchable inventory with status filters.
- Record detail, **Adjust stock**, input validation and updated metrics.
- Free in-memory demo; optional FastAPI + SQLite repository with optimistic revision checks.
- Server-side bearer-token gate for hosted private demos.

## App screenshots

Captured from the actual Flutter app in a 390 × 844 logical-pixel widget test, using sample data. These are not device or store-release screenshots.

| Overview | Workspace |
|---|---|
| <img src="docs/screenshots/overview.png" width="250" alt="Overview screen" /> | <img src="docs/screenshots/workspace.png" width="250" alt="Workspace screen" /> |

| Record detail | Insights |
|---|---|
| <img src="docs/screenshots/detail.png" width="250" alt="Detail screen" /> | <img src="docs/screenshots/insights.png" width="250" alt="Insights screen" /> |

## Architecture

```text
lib/features/workspace/
  domain/        immutable models, configuration, deterministic rules
  data/          repository interface, sample and HTTP implementations
  presentation/  Cubit state, overview, workspace, detail, insights
backend/         FastAPI, SQLite, domain rules, API tests
test/            Flutter behavior tests
```

## Run Flutter

```sh
flutter pub get
flutter run
```

Demo changes are in memory and reset when the application restarts.

## Run Python locally

```sh
python -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
uvicorn backend.app:demo_app --factory --host 127.0.0.1 --port 8000
```

Android emulator debug build (cleartext enabled only in the debug manifest): `flutter run --dart-define=API_URL=http://10.0.2.2:8000`.
iOS simulator: use `http://127.0.0.1:8000` with debug-only transport allowances; real devices need configured HTTPS. The local demo endpoint is not intended for public hosting.

Live reviewer sandbox: use the provided Dockerfile and Render Blueprint. A private random bearer token is generated on Render. Supply the service HTTPS URL and token in a private developer build only. Build-time tokens are extractable; do not distribute binaries containing secrets. SQLite on free Render is ephemeral. No hosting deployment is claimed.

## Quality gates

```sh
python -m unittest discover -s backend/tests -v
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Local verification: the Python API suite, Dart static analysis, and the Flutter screen-flow widget test passed on Flutter 3.50.4. The screenshots are rendered by that widget test. GitHub Actions configuration is included. Native device builds and hosted end-to-end networking require separate verification.

## Scope

Manual SKU lookup and stock adjustment; rule-based reorder threshold. No physical barcode scanner, demand forecast model or production identity/roles.

No employer code, credentials or private data are used. This is a portfolio MVP, not a production service.
