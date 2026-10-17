# 🍔 FlavorCraft — Modern Flutter Recipe App

<p align="center">
  <img src="https://raw.githubusercontent.com/flutter/assets/master/flutter_logo.png" width="80" alt="Flutter Logo"/>
</p>

<p align="center">
  <b>A beautiful, fast, and responsive Recipe Application built with Flutter, Firebase Authentication, Cloud Messaging, Dio, Hive, and GoRouter.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.41+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.11+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Firebase-Auth%20&%20FCM-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase"/>
  <img src="https://img.shields.io/badge/Networking-Dio-blue?style=for-the-badge" alt="Dio"/>
  <img src="https://img.shields.io/badge/Storage-Hive-orange?style=for-the-badge" alt="Hive"/>
  <img src="https://img.shields.io/badge/Navigation-Go__Router-teal?style=for-the-badge" alt="GoRouter"/>
  <img src="https://img.shields.io/badge/State-Provider-indigo?style=for-the-badge" alt="Provider"/>
  <img src="https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge" alt="License"/>
</p>

---

## 📸 App Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center"><b>🏠 Home & Recipe of the Day</b></td>
      <td align="center"><b>📖 Recipe Details & Checklist</b></td>
      <td align="center"><b>❤️ Saved Favorites (Offline)</b></td>
    </tr>
    <tr>
      <td><img src="screenshots/home_screen.jpg" width="260" alt="Home Screen"/></td>
      <td><img src="screenshots/recipe_detail_screen.jpg" width="260" alt="Recipe Details Screen"/></td>
      <td><img src="screenshots/favorites_screen.jpg" width="260" alt="Favorites Screen"/></td>
    </tr>
  </table>
</div>

---

## ✨ Features

- 🌟 **Featured "Recipe of the Day"**: Highlighted daily pick with quick navigation to cooking steps.
- 🏷️ **Category Explorer**: Seamlessly filter recipes by categories (*Beef, Chicken, Seafood, Dessert, Pasta, Vegetarian, etc.*).
- 🔍 **Live Search**: Instant keyword search across meal recipes with instant feedback and empty states.
- 🔐 **Firebase Authentication**: Email & password user registration, secure login, password reset links, and guest browsing mode.
- 📲 **Push Notifications (FCM)**: Real-time Firebase Cloud Messaging with foreground floating notification banners, background processing, and device token tester.
- 👤 **User Profile & Account**: Personalized greeting, account details, copyable device FCM token, and safe logout.
- 📝 **Interactive Ingredient Checklist**: Tap to check off ingredients as you prepare them, complete with ingredient thumbnails from TheMealDB.
- 👨‍🍳 **Step-by-Step Instructions**: Clean numbered instruction cards formatted for easy reading in the kitchen.
- 🎬 **Video Tutorials**: One-tap launch to YouTube video cooking tutorials.
- ❤️ **Offline Favorites Persistence with Hive**: Bookmark favorite recipes with local offline storage that loads instantly even with no internet connection.
- 🎨 **Modern Design & Animations**: Warm culinary color scheme, Google Fonts (*Plus Jakarta Sans*), smooth Hero transitions, and micro-interactions.

---

## 🛠️ Tech Stack & Libraries

| Package | Version | Purpose |
| :--- | :--- | :--- |
| [**firebase_core**](https://pub.dev/packages/firebase_core) | `^5.0.0` | Core Firebase engine with safe cross-platform initialization |
| [**firebase_auth**](https://pub.dev/packages/firebase_auth) | `^7.0.0` | User account creation, email/password login, and session persistence |
| [**firebase_messaging**](https://pub.dev/packages/firebase_messaging) | `^17.0.0` | Push notifications, FCM tokens, background handlers, and topics |
| [**go_router**](https://pub.dev/packages/go_router) | `^17.5.0` | Declarative routing with deep linking & path parameters |
| [**dio**](https://pub.dev/packages/dio) | `^5.11.0` | High-performance HTTP client for fetching meals, categories, and recipe details |
| [**hive**](https://pub.dev/packages/hive) & [**hive_flutter**](https://pub.dev/packages/hive_flutter) | `^2.2.3` | Lightweight, blazing-fast NoSQL key-value database for saving favorite recipes offline |
| [**provider**](https://pub.dev/packages/provider) | `^6.1.5` | Reactive state management for auth, categories, search, and favorites |
| [**cached_network_image**](https://pub.dev/packages/cached_network_image) | `^3.4.1` | Smooth image loading with disk caching and elegant placeholders |
| [**google_fonts**](https://pub.dev/packages/google_fonts) | `^8.2.1` | Modern typography using Google Fonts (*Plus Jakarta Sans*) |
| [**flutter_animate**](https://pub.dev/packages/flutter_animate) | `^4.5.2` | Fluid entrance animations and micro-interactions |
| [**url_launcher**](https://pub.dev/packages/url_launcher) | `^6.3.2` | Launch external YouTube tutorial videos and web sources |

---

## 📂 Project Architecture

```
lib/
├── main.dart                      # App entry point, Firebase init & MultiProvider setup
├── models/
│   ├── category.dart              # Category model with JSON serialization
│   └── recipe.dart                # Recipe & Ingredient models (JSON & Hive Map adapters)
├── providers/
│   ├── auth_provider.dart         # Authentication state management (login, signup, reset)
│   ├── favorites_provider.dart    # Manages saved favorites with reactive UI updates
│   └── recipe_provider.dart       # Manages categories, search state & recipe details
├── router/
│   └── app_router.dart            # GoRouter configuration (/login, /register, /profile, etc.)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart      # Email/Password sign-in with reset password dialog
│   │   └── register_screen.dart   # New user account registration
│   ├── favorites_screen.dart      # Saved offline favorites list with instant search
│   ├── home_screen.dart           # Home view with hero banner, categories & recipe grid
│   ├── profile_screen.dart        # Account info, FCM Token viewer & sign-out
│   └── recipe_detail_screen.dart  # Detailed view with ingredients checklist & steps
├── services/
│   ├── api_service.dart           # Dio client connecting to TheMealDB API
│   ├── auth_service.dart          # Firebase Auth service with user-friendly error mappings
│   ├── favorites_service.dart     # Hive storage service for local favorites box
│   └── notification_service.dart  # FCM push notification handlers & token lifecycle
├── theme/
│   └── app_theme.dart             # Colors, typography, borders, and card styling
└── widgets/
    ├── category_chip.dart         # Selectable category pill
    ├── ingredient_item.dart       # Checkable ingredient tile
    └── recipe_card.dart           # Recipe card with hero image & favorite heart toggle
```

---

## 🔒 Security & Firebase Configuration

This repository follows industry-standard security practices:
- **Git Protection**: Sensitive Firebase configuration files (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`), private keystores (`*.keystore`, `*.jks`), and `key.properties` are explicitly excluded from version control via [`.gitignore`](file:///.gitignore).
- **Graceful Fallback**: If `google-services.json` is not present, the app gracefully runs in guest mode without crashing.
- **Template Provided**: See [android/app/google-services.json.example](file:///android/app/google-services.json.example) for the expected JSON structure.

### Setting Up Firebase for Your Own Clone

1. Create a project at [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** -> **Email/Password**.
3. Register your Android app with package name `com.example.recipe_app`.
4. Download `google-services.json` and place it in:
   ```
   android/app/google-services.json
   ```
5. *(Optional)* To test Push Notifications:
   - Open the app, go to **Profile**, and tap **"Copy Token"**.
   - In Firebase Console, go to **Messaging** -> **Create your first campaign**.
   - Click **Send test message**, paste the device FCM token, and send.

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.11.0`)
- [Dart SDK](https://dart.dev/get-dart) (`>= 3.11.0`)
- Android Studio, VS Code, or Xcode (for iOS)

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Kanzu11/Recipe-mobile-app.git
   cd Recipe-mobile-app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Launch the application:**
   ```bash
   # Run on connected Mobile device / Emulator
   flutter run

   # Or run on Desktop (Windows)
   flutter run -d windows
   ```

### 📦 Building Release APK

To generate optimized, split-per-ABI APKs:
```bash
flutter build apk --split-per-abi
```
Generated APKs will be located in:
`build/app/outputs/flutter-apk/`

---

## 🌐 API Reference

This app consumes [TheMealDB Free Public API](https://www.themealdb.com/api.php):
- `GET /categories.php` — List all recipe categories
- `GET /filter.php?c={category}` — Filter meals by category
- `GET /search.php?s={query}` — Search meals by name
- `GET /lookup.php?i={id}` — Full recipe details by ID
- `GET /random.php` — Random meal for Recipe of the Day

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the issues page.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

Distributed under the **MIT License**. See `LICENSE` for more information.
