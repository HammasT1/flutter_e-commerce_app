<div align="center">

<img src="docs/readme/banner.svg" alt="Flutter E-Commerce: a premium shopping app built with Flutter" width="100%">

<img src="docs/readme/tagline.svg" alt="Fly-to-cart, Hero photos, Lottie animations, Clean Architecture, BLoC, Midnight Aurora theme" width="80%">

[![Flutter](https://img.shields.io/badge/Flutter-3.47-7C3AED?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.9-06B6D4?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![BLoC](https://img.shields.io/badge/State-BLoC-F472B6?style=for-the-badge)](https://bloclibrary.dev)
[![Architecture](https://img.shields.io/badge/Clean-Architecture-7C3AED?style=for-the-badge)](#-architecture)
[![Tests](https://img.shields.io/badge/Tests-100%2B%20passing-06B6D4?style=for-the-badge&logo=checkmarx&logoColor=white)](#-testing)

[![Debug APK](https://img.shields.io/github/actions/workflow/status/HammasT1/flutter_e-commerce_app/debug-apk.yml?style=flat-square&label=Debug%20APK&labelColor=0B0B1E&color=7C3AED&logo=githubactions&logoColor=white)](https://github.com/HammasT1/flutter_e-commerce_app/actions/workflows/debug-apk.yml)
[![Release](https://img.shields.io/github/v/release/HammasT1/flutter_e-commerce_app?style=flat-square&label=Download&labelColor=0B0B1E&color=06B6D4&logo=android&logoColor=white)](https://github.com/HammasT1/flutter_e-commerce_app/releases/latest)
![Platform](https://img.shields.io/badge/Platform-Android-F472B6?style=flat-square&labelColor=0B0B1E&logo=android&logoColor=white)

**[Features](#-features)** · **[Screenshots](#-screenshots)** · **[Design](#-design-system)** · **[Architecture](#-architecture)** · **[Getting started](#-getting-started)** · **[Download](#-download)**

</div>

<br>

## ✨ Overview

<table>
<tr>
<td width="42%" align="center">
<img src="docs/readme/demo.gif" alt="App demo: adding to cart, opening a product and switching tabs" width="300">
</td>
<td width="58%">

A shopping app that looks and feels like a real store, built to show
production-style Flutter work from end to end.

- 🛍️ **Complete shopping flow:** browse, search, filter, favorite, add to cart and check out
- 🌌 **Midnight Aurora theme:** violet-to-cyan gradients and glowing backgrounds, in light and dark mode
- 🎬 **Premium motion:** products fly into the cart, photos glide between screens, Lottie animations celebrate orders
- 🧠 **Smart touches:** *Recently viewed* history and *You may also like* suggestions
- 🏛️ **Clean Architecture + BLoC:** a domain, data and presentation split, with dependency injection
- ✅ **Well tested:** 100+ widget and unit tests, including overflow checks on 3 screen sizes in both themes
- 🚀 **CI/CD:** every version tag builds an installable APK on GitHub Releases

</td>
</tr>
</table>

<img src="docs/readme/divider.svg" alt="" width="100%">

## 📱 Screenshots

<div align="center">

### Light mode

| Home | Recently viewed | Product details | Product info |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home_light.jpg" width="200" alt="Home, light mode"> | <img src="docs/screenshots/recent_light.jpg" width="200" alt="Recently viewed strip, light mode"> | <img src="docs/screenshots/details_light.jpg" width="200" alt="Product details, light mode"> | <img src="docs/screenshots/details_info_light.jpg" width="200" alt="Product info and suggestions, light mode"> |

### Dark mode

| Home | Product details | Cart | Profile |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home_dark.jpg" width="200" alt="Home, dark mode"> | <img src="docs/screenshots/details_dark.jpg" width="200" alt="Product details, dark mode"> | <img src="docs/screenshots/cart_dark.jpg" width="200" alt="Cart, dark mode"> | <img src="docs/screenshots/profile_dark.jpg" width="200" alt="Profile, dark mode"> |

| Search | Favorites | Empty state (Lottie) |
|:---:|:---:|:---:|
| <img src="docs/screenshots/search_dark.jpg" width="200" alt="Search, dark mode"> | <img src="docs/screenshots/favorites_dark.jpg" width="200" alt="Favorites, dark mode"> | <img src="docs/screenshots/empty_favorites_dark.jpg" width="200" alt="Animated empty favorites"> |

</div>

<img src="docs/readme/divider.svg" alt="" width="100%">

## 🚀 Features

<table>
<tr>
<td valign="top" width="50%">

### 🛍️ Shopping
- Product catalog with brands, ratings, reviews, stock and sale prices
- Category chips with live item counts
- Search by name, brand or category, plus sorting by name or price
- Product details with description, availability, shipping and warranty
- Cart with quantity controls and an order summary, plus *Undo* right after adding
- Favorites (wishlist) with one-tap add to cart
- Checkout and an animated order confirmation

</td>
<td valign="top" width="50%">

### 🎬 Motion & feel
- **Fly-to-cart:** the product photo arcs into the cart icon with a trail and a ripple, then the badge counts up
- **Hero photos** that glide from any card into the details page
- **Zoom-through page transitions** and fade-scale dialogs
- **Lottie animations** for empty states and order success
- Staggered card entrances
- Respects the phone's *reduce animations* setting

</td>
</tr>
<tr>
<td valign="top">

### 🧭 Navigation & personalization
- Floating bottom navigation: Home, Search, Cart, Favorites, Profile
- **Recently viewed** strip on Home, saved between launches
- **You may also like** suggestions ranked by category, price and rating
- Light / dark / system theme, remembered between launches
- Android back button returns to Home before leaving the app

</td>
<td valign="top">

### 🛠️ Engineering
- Clean Architecture: `domain`, `data` and `presentation` layers
- BLoC / Cubit state management with `flutter_bloc`
- Dependency injection with `get_it`
- Theme tokens through a `ThemeExtension` (`context.palette`)
- Optimized assets: square-cropped JPEG photos (59 MB → 0.5 MB)
- GitHub Actions pipeline: analyze → test → build → release

</td>
</tr>
</table>

<img src="docs/readme/divider.svg" alt="" width="100%">

## 🎨 Design system

<div align="center">
<img src="docs/readme/palette.svg" alt="Midnight Aurora palette" width="88%">
</div>

<br>

The **Midnight Aurora** theme is defined once in
[`app_palette.dart`](lib/core/theme/app_palette.dart) and used everywhere
through `context.palette`, so light and dark mode always match:

| Token | Light | Dark | Used for |
|---|---|---|---|
| `primary → primaryEnd` | `#7C3AED → #06B6D4` | same | Buttons, app bars, headlines, badges |
| `accent` | `#F472B6` | same | Favorites, sale tags, highlights |
| `background` | `#F6F5FF` | `#0B0B1E` | Aurora backdrop behind every screen |
| `surface` | `#FFFFFF` | `#15152E` | Cards, sheets, the navigation bar |

<img src="docs/readme/divider.svg" alt="" width="100%">

## 🏛️ Architecture

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#7C3AED','primaryTextColor':'#ffffff','primaryBorderColor':'#06B6D4','lineColor':'#06B6D4','secondaryColor':'#15152E','tertiaryColor':'#0B0B1E','fontFamily':'Segoe UI, Helvetica, Arial'}}}%%
flowchart LR
    subgraph P[Presentation]
        UI[Pages & widgets] --> B[BLoCs & Cubits]
    end
    subgraph D[Domain]
        UC[Use cases] --> E[Entities]
        UC --> RI[Repository interface]
    end
    subgraph DA[Data]
        R[Repository impl] --> M[Models]
    end
    B --> UC
    R -. implements .-> RI
    DI((get_it)) -. injects .-> B
    DI -. injects .-> R
```

<details>
<summary><b>📂 Project structure</b></summary>

```text
lib/
├── core/
│   ├── theme/            # AppPalette tokens, AppTheme, ThemeCubit
│   └── widgets/          # Aurora background, gradient text, Lottie views
├── features/shop/
│   ├── domain/           # Product entity, repository contract, use cases
│   ├── data/             # Models and repository implementation
│   └── presentation/
│       ├── bloc/         # Shop, Cart, Favorites, Order, Recently viewed
│       ├── pages/        # Home, Search, Cart, Favorites, Profile, Details, Checkout…
│       └── widgets/      # Fly-to-cart, product image, product shelf…
└── main.dart             # Dependency injection and app entry point

assets/
├── images/products/      # Optimized product photos
└── animations/           # Lottie JSON animations

test/                     # Widget and unit tests, plus helpers
.github/workflows/        # Debug APK pipeline
```

</details>

<img src="docs/readme/divider.svg" alt="" width="100%">

## 🧰 Tech stack

| | Package | Purpose |
|---|---|---|
| 🧠 | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | State management (BLoC / Cubit) |
| 💉 | [`get_it`](https://pub.dev/packages/get_it) | Dependency injection |
| ⚖️ | [`equatable`](https://pub.dev/packages/equatable) · [`dartz`](https://pub.dev/packages/dartz) | Value equality · `Either` results |
| 💾 | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Theme and recently viewed storage |
| 🎞️ | [`lottie`](https://pub.dev/packages/lottie) · [`animations`](https://pub.dev/packages/animations) | Lottie animations · shared-axis transitions |
| 🌐 | [`dio`](https://pub.dev/packages/dio) · [`intl`](https://pub.dev/packages/intl) | Networking · formatting |

<img src="docs/readme/divider.svg" alt="" width="100%">

## ⚡ Getting started

**Prerequisites:** Flutter 3.47+ (Dart 3.9+), Android Studio or the Android SDK, and JDK 17+.

```bash
# 1. Clone
git clone https://github.com/HammasT1/flutter_e-commerce_app.git
cd flutter_e-commerce_app

# 2. Install packages
flutter pub get

# 3. Run on an emulator or a connected phone
flutter run
```

<details>
<summary><b>Useful commands</b></summary>

```bash
flutter analyze                      # static analysis
flutter test --concurrency=1         # run the test suite
flutter build apk --debug            # build a debug APK
flutter build apk --release          # build a release APK
```

</details>

<img src="docs/readme/divider.svg" alt="" width="100%">

## 📦 Download

Every version tag builds a **debug APK** with GitHub Actions and attaches it
to a release.

<div align="center">

[![Download the latest APK](https://img.shields.io/badge/Download-Latest%20APK-7C3AED?style=for-the-badge&logo=android&logoColor=white)](https://github.com/HammasT1/flutter_e-commerce_app/releases/latest)

</div>

To publish a new build:

```bash
git tag -a v1.1.0 -m "v1.1.0"
git push origin v1.1.0
```

The [workflow](.github/workflows/debug-apk.yml) then analyzes the code,
runs the tests, builds `flutter-ecommerce-app-1.1.0-debug.apk` and publishes
it on the [Releases](https://github.com/HammasT1/flutter_e-commerce_app/releases) page.

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✅ Testing

```bash
flutter test --concurrency=1
```

The suite covers:

- **Layout:** every screen at 3 phone sizes in light and dark mode, checked for overflow
- **Flows:** tab navigation, Android back, category filters, search, cart and favorites
- **Motion:** fly-to-cart, page transitions, Lottie animations and the reduce-animations setting
- **Logic:** theme persistence, recently viewed history and recommendation ranking

Tests render with the real Roboto font, so text is measured the same way as on a phone.

<img src="docs/readme/divider.svg" alt="" width="100%">

## 🗺️ Roadmap

- [x] Rich product data, categories, search and sorting
- [x] Dark mode and the Midnight Aurora theme
- [x] Hero photos, fly-to-cart, page transitions, Lottie animations
- [x] Bottom navigation, Recently viewed, You may also like
- [x] CI pipeline with downloadable APKs
- [ ] Home banner carousel and flash-sale countdowns
- [ ] Advanced filters: price range, rating, in stock
- [ ] Pull-to-refresh and infinite scroll
- [ ] Stripe payments (test mode)
- [ ] Push notifications

<img src="docs/readme/divider.svg" alt="" width="100%">

## 👤 Author

<div align="center">

**Muhammad Hammas Rasheed**

[![GitHub](https://img.shields.io/badge/GitHub-HammasT1-0B0B1E?style=for-the-badge&logo=github&logoColor=white)](https://github.com/HammasT1)

If you like this project, please consider giving it a ⭐

</div>

<img src="docs/readme/footer.svg" alt="" width="100%">
