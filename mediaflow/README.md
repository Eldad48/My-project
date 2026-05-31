# MediaFlow — AI-Based Multimedia Recommendation System

A Flutter application with Supabase backend, inspired by TikTok, Instagram, and YouTube.

---

## Features

- **Login & Signup** — Supabase Auth with JWT session management
- **Onboarding** — Category preference selection (stored in Supabase)
- **TikTok-style feed** — Full-screen vertical scroll, auto-play videos, like/share
- **Instagram-style Explore** — Staggered grid, search, category filter, detail view
- **YouTube-style Subscriptions** — Creator avatar row, subscription content feed
- **Upload** — Photo/video upload to Supabase Storage with metadata
- **Profile** — User stats, posts grid, sign out

---

## Setup Instructions

### 1. Prerequisites

- Flutter SDK 3.x → https://docs.flutter.dev/get-started/install
- Android Studio or VS Code with Flutter extension
- A Supabase account → https://supabase.com

### 2. Supabase Setup

1. Go to https://app.supabase.com and create a new project.
2. In the SQL Editor, paste and run the full contents of `supabase_setup.sql`.
3. Copy your **Project URL** and **anon/public API key** from:
   - Settings → API → Project URL
   - Settings → API → Project API Keys → `anon` (public)

### 3. Configure the App

Open `lib/main.dart` and replace:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',        // ← paste your Project URL here
  anonKey: 'YOUR_SUPABASE_ANON_KEY', // ← paste your anon key here
);
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

```bash
# Android
flutter run

# iOS (macOS only)
flutter run -d ios

# Chrome (web preview)
flutter run -d chrome
```

---

## Project Structure

```
lib/
├── main.dart                    # App entry point, Supabase init
├── router.dart                  # GoRouter navigation config
├── models/
│   └── content_item.dart        # ContentItem data model + demo data
├── services/
│   ├── auth_service.dart        # Supabase Auth integration
│   └── content_service.dart     # Content CRUD, interactions, follows
├── providers/
│   └── providers.dart           # Riverpod providers
└── screens/
    ├── auth/
    │   ├── login_screen.dart     # Login screen
    │   ├── signup_screen.dart    # Registration screen
    │   └── onboarding_screen.dart # Category preference picker
    ├── home/
    │   ├── home_shell.dart       # Bottom nav shell
    │   ├── feed_screen.dart      # TikTok-style vertical feed
    │   ├── explore_screen.dart   # Instagram-style grid + search
    │   ├── subscriptions_screen.dart # YouTube-style subscriptions
    │   └── profile_screen.dart   # User profile
    └── upload/
        └── upload_screen.dart    # Media upload form
```

---

## Authentication Flow

```
App launch
   │
   ├── No session → Login Screen
   │       │
   │       ├── Sign Up → Supabase Auth signup
   │       │     → Database trigger creates profile row
   │       │     → Navigate to Onboarding
   │       │
   │       └── Sign In → signInWithPassword()
   │             → JWT stored in flutter_secure_storage
   │             → Navigate to Home Feed
   │
   └── Session found → Restore tokens → Home Feed
```

---

## Recommendation Logic

The feed fetches content from Supabase ordered by recency. In a production deployment, replace the `getFeed()` method in `content_service.dart` with a call to a Supabase Edge Function that runs the hybrid recommendation algorithm using `pgvector` cosine similarity.

See `supabase_setup.sql` for the `embedding_vector vector(512)` column — connect this to your chosen embedding API (e.g. OpenAI embeddings, Hugging Face) in a Supabase Edge Function.

---

## Demo Mode

If Supabase is not configured or returns no content, the app automatically falls back to **demo data** with 6 sample content items loaded from `models/content_item.dart`. This lets you explore all screens immediately.

---

## Tech Stack

| Layer       | Technology                     |
|-------------|-------------------------------|
| UI          | Flutter 3.x / Dart 3.x        |
| State       | Riverpod 2.x                  |
| Routing     | GoRouter 13.x                 |
| Backend     | Supabase (PostgreSQL + Auth + Storage) |
| Auth        | Supabase Auth (JWT)           |
| Storage     | Supabase Storage              |
| Token store | flutter_secure_storage         |
| Video       | video_player                  |
| Images      | cached_network_image          |
| Vector DB   | pgvector (PostgreSQL extension)|

---

## License

MIT — use freely for academic and personal projects.
