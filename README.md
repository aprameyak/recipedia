# Recipedia

Recipedia is a Flutter app for sharing and browsing recipes, backed by Supabase for accounts and profiles. The repo also contains a small Next.js site in `webapp/` with the app's landing, support, and privacy pages.

Recipedia started as ChefSocial.

## Project status

Auth, profiles and published recipes use Supabase. The home feed shows the newest posts first. Search matches recipe titles, descriptions, ingredients and tags. The post screen saves recipes for the signed-in user. Favorites are still a placeholder.

## Features

- Email/password sign up, login, and password reset through Supabase Auth, with an auth gate that routes signed-in users to the home screen (`lib/auth/`)
- User profiles stored in a Supabase `profiles` table, with display name, bio, and privacy flag (`lib/services/profile_service.dart`)
- Profile photo upload from camera or gallery with cropping, stored in a Supabase `avatars` storage bucket (`lib/utils/image_picker_utils.dart`)
- Published recipe feed with search and category filters
- Optional random food background on the home screen from the Pexels API

## Tech stack

- Mobile app: Flutter, Dart, `supabase_flutter`, `image_picker`, `image_cropper`, `flutter_dotenv`
- Backend: Supabase (Auth, Postgres, Storage)
- Web site: Next.js 15, React 19, TypeScript, Tailwind CSS 4
- Experimental: a Rust crate in `rust/` wired up with `flutter_rust_bridge`, not currently called by the app

## Getting started

### Flutter app

Prerequisites: Flutter with Dart SDK 3.8 or newer. Because `rust_builder/` is a path dependency, a Rust toolchain may also be needed to build the native library.

1. `pubspec.yaml` lists `assets/backend/credentials/.env` as an asset, and that file is gitignored, so create it before building:

   ```sh
   mkdir -p assets/backend/credentials
   touch assets/backend/credentials/.env
   ```

   The only variable the app reads from it is `PEXELS_API` (optional; without it the home screen uses a fixed fallback image).

2. Install packages and run:

   ```sh
   flutter pub get
   flutter run
   ```

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` in the asset above to override the defaults in `lib/main.dart`. Use a public client key only. The asset ships with the app. For a new project, run `database_setup.sql` in the Supabase SQL editor. It creates the `profiles`, `recipes` and `favorites` tables, row level security policies, the new-user trigger, and the `avatars` storage bucket.

### Web site

```sh
cd webapp
npm install
npm run dev
```

`npm run lint` and `npm run build` are what CI runs (`.github/workflows/ci.yml`).

### Tests

```sh
flutter analyze --no-fatal-infos
flutter test
```

Unit tests in `test/` cover the recipe and profile models, `RecipeService`, and `RecipeCard`. CI runs these, the web site lint and build, and `cargo check` for the Rust crate.

## How it works

- `lib/main.dart` loads the `.env` asset, initializes Supabase, and shows `AuthGate` (`lib/auth/gate.dart`), which listens to Supabase auth state and shows either the login page or the home page.
- After login, a bottom navigation bar (`lib/widgets/main_scaffold_with_bottom_navbar.dart`) switches between home, search, post, favorites, and profile pages in `lib/pages/`.
- `ProfileService` reads and writes the `profiles`, `recipes` and `favorites` tables and the `avatars` bucket. `RecipeService` loads published recipes and author profiles from Supabase.
- `webapp/` is a separate Next.js App Router site with `/`, `/support`, and `/privacy` pages. It does not talk to Supabase.

## Project structure

```
lib/                Flutter app (auth, pages, services, models, widgets, theme)
lib/src/rust/       Generated flutter_rust_bridge bindings
rust/               Experimental Rust crate (not used by the app yet)
rust_builder/       Cargokit build glue for the Rust crate
webapp/             Next.js landing, support, and privacy site
database_setup.sql  Supabase schema, policies, and storage bucket
docs/               Product requirement docs
test/               Flutter unit and widget tests
android/ ios/ web/ macos/ linux/ windows/   Flutter platform folders
```

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for setup and the checks to run before opening a PR.

## License

MIT, see [LICENSE](LICENSE).
