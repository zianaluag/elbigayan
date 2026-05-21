# Elbigayan

> An Elbi-grown food sharing app — turning surplus into solidarity.

<p align="center">
  <img src="lib/assets/circular_elbigayan_logo.png" alt="Elbigayan logo" width="160 " style="border-radius: 20%"/>
</p>

<p align="center">
  <img alt="Flutter"  src="https://img.shields.io/badge/Flutter-3.22%2B-blue?logo=flutter">
  <img alt="Dart"     src="https://img.shields.io/badge/Dart-3.11%2B-0175C2?logo=dart">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase">
  <img alt="Status"   src="https://img.shields.io/badge/status-WIP-orange">
</p>

A mobile application built with **Flutter** and **Firebase** as the final course requirement for **CMSC 23 (Mobile Computing)**. Elbigayan lets community members in Elbi post and request surplus food and ingredients, and confirm successful exchanges through a secure QR handshake, overall reducing food waste while feeding the community.

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Firebase Setup](#firebase-setup)
- [Team](#team)
- [Acknowledgments](#acknowledgments)

---

## Features

### Core Features

- **User Roles & Verification**
  - Community Member role for posting surplus food and requesting items
  - Verification selfie taken in-app to earn a "Verified" badge
  - Interests & dietary tags (Vegan, Halal, Home-Cooked, Raw Ingredients, etc.) for personalized feed filtering
- **The Pantry (CRUD)**
  - Post surplus items with a photo and a timestamped expiration date
  - Request system: claim an item, owner accepts, item becomes "Reserved"
- **QR Handshake**
  - Giver generates a QR code in-app
  - Receiver scans the QR code at the moment of exchange
  - Posting status auto-updates to "Completed"
- **Real-Time Proximity & Alerts**
  - Push notifications for new items matching a user's dietary tags within their discovery radius
  - Pick-up reminder 1 hour before the agreed meet-up
  - Toggleable notification settings and adjustable discovery radius

### Optional Features

> [TODO] tick items na gagawin natin

- [ ] Recipe Suggestions based on items currently in the feed
- [ ] In-App Messaging for coordinating meet-ups
- [ ] Dark Mode (system-wide theme support)
- [ ] Community Leaderboard with "Top Givers" badges
- [ ] [TODO: extra feature we want to pitch to the lab instructor]

---

## Screenshots

> [TODO] drop in screenshots once matapos project

| Auth | Feed | Post Item | QR Handshake | Profile |
| :--: | :--: | :--: | :--: | :--: |
| _coming soon_ | _coming soon_ | _coming soon_ | _coming soon_ | _coming soon_ |

---

## Tech Stack

**Framework**
- Flutter `3.22+` / Dart `3.11+`

**Backend & Services**
- Firebase Authentication — sign-up, sign-in, session
- Cloud Firestore — surplus items, users, requests

**State Management**
- `provider`

**Currently Installed Packages**
- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `provider`
- `intl`
- `cupertino_icons`

**Planned Packages**

> [TODO] finalize this after

- `qr_flutter` — QR code generation (Giver side)
- `mobile_scanner` — QR code scanning (Receiver side)
- `image_picker` — selfie & item photo capture
- `geolocator` — device location for the discovery radius
- [TODO: location autocomplete package — `flutter_google_places_sdk` or similar]
- [TODO: push notifications — `firebase_messaging` or `flutter_local_notifications`]

---

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── api/                # firebase service classes
├── models/             # data models (user, food item, etc.)
├── providers/          # auth_provider, food_item_provider, ...
├── screens/            # sign_in, sign_up, home, feed, profile, ...         
└── assets/             # logo & images
```

> [TODO] update this once ma-finalize folder layout.

---

## Getting Started

### Prerequisites

- Flutter SDK `3.22+`
- Dart `3.11+`
- Android Studio or VS Code with the Flutter extension
- Android emulator (Pixel 5 recommended, as configured in lab)
- A Firebase project (see [Firebase Setup](#firebase-setup))

### Installation

```bash
# clone the repo
git clone [TODO: paste dito url]
cd project-fluttards

# install dependencies
flutter pub get

# run the app
flutter run
```

---

## Firebase Setup

> [TODO] document the exact steps once Firebase is fully wired. Draft below.

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password).
3. Enable **Cloud Firestore** (test mode for development).
4. Install the FlutterFire CLI and configure the app:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
6. The generated `firebase_options.dart` is consumed by `main.dart`.

---

## Team

| Name | GitHub Link |
| :-- | :-- |
| Zander Ian C. Aluag | [@TODO](https://github.com/TODO) |
| Lance Gabriel Barroso | [@TODO](https://github.com/TODO) |
| Benj Rodio | [@TODO](https://github.com/TODO) |
| Max Ivan Sangkal | [@TODO](https://github.com/TODO) |

**Course:** CMSC 23 — Mobile Computing  
**Term:** 2nd Semester, A.Y. 2025–2026  
**Instructor:** SIR JC MALAKAS

---

## Acknowledgments
