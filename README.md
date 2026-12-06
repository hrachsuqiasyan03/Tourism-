# ArmTravel

ArmTravel is a Flutter travel-planning app for Armenia backed by an Express REST API. Catalog content, accounts, favorites, selected places, search history, trips, expenses, and road routing are served by the backend. OpenStreetMap tiles remain in the Flutter map.

## Run locally

Requirements: Node.js 22+ and Flutter.

```sh
cd backend
cp .env.example .env
# Set JWT_SECRET in .env to a random secret of at least 32 characters.
npm install
npm run seed
npm test
npm run dev
```

The API listens on port `3000` by default and creates `backend/data/armtravel.db`. Set `DATABASE_FILE`, `PORT`, `OSRM_BASE_URL`, and `CORS_ORIGINS` in `backend/.env` as needed. The development OSRM endpoint is the public OSRM demo service; production deployments should use an appropriately managed routing service.

In another terminal:

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` reaches the host machine from the Android emulator. For iOS simulator or web, use `http://localhost:3000`. Android cleartext access is enabled only in the debug manifest; production API URLs must use HTTPS. The default Flutter API URL is the Android emulator address.

## Catalog data

The extractor was run once before removing the Dart catalog:

```sh
cd backend && npm run extract-seed
```

Seed JSON files retain original Armenian content, coordinates, image asset paths, and IDs. The source contained 11 regions, 36 cities, and **73 unique places** (IDs 1–73), although the migration brief expected 74; no additional place was fabricated. `npm run seed` is idempotent.

## REST API

Authenticated endpoints require `Authorization: Bearer <token>`. Errors use `{ "error": { "code": "...", "message": "..." } }`.

| Area | Routes |
|---|---|
| Auth | `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `PUT /auth/me` |
| Catalog | `GET /regions[/:id]`, `GET /cities[/:id]?region=`, `GET /places[/:id]?query=&region=&city=&type=&page=&limit=` |
| User data | `GET/POST/DELETE /favorites`, `GET/PUT /selected-places`, `GET/POST/DELETE /search-history` |
| Trips | `GET/POST /trips`, `GET/PUT/DELETE /trips/:id`, `POST /trips/:id/duplicate`, visit/day-order and expense endpoints, `GET /trips/:id/summary` |
| Routing | `POST /routes` with 2–25 `{lat,lng}` waypoints (authentication optional) |
| Health | `GET /health` |

Routing validates Armenia waypoints, applies the safe-corridor fallback, and caches validated OSRM responses in memory. Catalog images remain Flutter asset paths under `assets/images/`.

## App behavior

Guests can browse catalog content and maps. Favorites, trips, and profile actions require an account. Successful login sessions and user-owned data are restored from the API on launch. Catalog responses are cached locally for offline browsing when a cache already exists.

The map uses OpenStreetMap tiles through `flutter_map`; the app displays OpenStreetMap attribution. Location is requested only when **My Location** is tapped.
