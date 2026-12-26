# KindDrop

**A Flutter app that connects people who have surplus food with NGOs that can collect it.**

![Flutter](https://img.shields.io/badge/Flutter-3.38%2B-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Backend-Firebase-DD2C00?logo=firebase&logoColor=white)
![Platform](https://img.shields.io/badge/Target-Android-3DDC84?logo=android&logoColor=white)
[![Checks](https://github.com/akshatkumark94-dotcom/KindDrop/actions/workflows/checks.yml/badge.svg)](https://github.com/akshatkumark94-dotcom/KindDrop/actions/workflows/checks.yml)
![Status](https://img.shields.io/badge/Status-Prototype-orange)

| Welcome | Donor sign-up | NGO registration | Chat assistant |
|---|---|---|---|
| <img src="docs/screenshots/welcome.png" width="200" alt="Welcome screen with donor and NGO options"> | <img src="docs/screenshots/donor-sign-up.png" width="200" alt="Donor sign-up form with name and phone number"> | <img src="docs/screenshots/ngo-registration.png" width="200" alt="NGO registration form"> | <img src="docs/screenshots/chat-assistant.png" width="200" alt="Chat assistant asking what to donate"> |

[The problem](#the-problem) · [Features](#features) · [How it works](#how-it-works) · [Setup](#setup) · [Limitations](#limitations) · [Contributing](#contributing) · [License](#license)

## The problem

Weddings, restaurants and homes often have good food left over and only a few hours to use it. Donors rarely know which NGO is nearby or whether it can collect. KindDrop puts the offer, the reply and the pickup in one place.

## Features

**For donors**

- Offer food with a photo, quantity, freshness and notes
- See registered NGOs within 15 km on a map
- Follow a donation from request to delivery
- Chat with the NGO about the pickup
- Let Gemini suggest the details from a photo, then check and edit them
- Get help filling in a donation from a chat assistant

**For NGOs**

- See new donations as they arrive, then accept or reject them
- Mark food as being picked up or delivered
- Post community needs that donors can see
- Track received food in a simple inventory

### What works today

| Feature | Status |
|---|---|
| Donation requests, live status, chat and inventory | Implemented with Firestore |
| Map of nearby NGOs | Implemented with geohash search |
| Phone verification at sign-up and login | Implemented with Firebase Auth |
| Gemini chat assistant | Implemented, needs your own API key |
| Food photo analysis | Implemented, needs your own API key. Donors can fill in the form without it |
| Push notifications | Partial. Device tokens are saved, but nothing in this repository sends the messages |

> [!WARNING]
> The AI estimate describes how food looks in a photo. It cannot confirm that food is safe to eat.

## How it works

```mermaid
flowchart LR
    D[Donor app] -->|small photo| F
    D -->|donation request| F[(Cloud Firestore)]
    D <-->|photo details and chat| G[Gemini API]
    F -->|live updates| N[NGO dashboard]
    N -->|accept, pick up, deliver| F
    F -->|status and chat| D
```

A donation moves through these states:

`pending` → `accepted` → `picking_up` → `delivered`

An NGO can also mark a pending donation as `rejected`.

## Setup

### You need

- Flutter 3.38.1 or newer, with Dart 3.11.4 or newer
- A Firebase project
- A [Gemini API key](https://aistudio.google.com/apikey)
- A Google Maps API key
- An Android device or emulator

### 1. Get the code

```bash
git clone https://github.com/akshatkumark94-dotcom/KindDrop.git
cd KindDrop
flutter pub get
```

### 2. Connect your Firebase project

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

In the Firebase console, turn on:

- **Authentication:** Phone and Email/Password
- **Cloud Firestore**

Copy `firestore.rules` into **Firestore > Rules** and publish it.

To approve an NGO, create its user under **Authentication**. Then add a document to the `ngo_accounts` collection, with the User UID as its ID.

### 3. Add your keys

Copy the example file, then put your Gemini key in `.env`:

```bash
cp .env.example .env
```

Put your Maps key in `android/app/src/main/AndroidManifest.xml`. Git ignores `.env`. Restrict the Maps key to your app.

### 4. Run it

```bash
flutter run --dart-define-from-file=.env
```

Run the tests with `flutter test`.

To open the NGO dashboard, use the NGO login with an approved account.

## Project structure

```text
lib/
├── main.dart        # App start and sign-in check
├── models/          # Food photo results
├── screens/         # Donor and NGO screens
├── services/        # Auth, donations, NGOs, location, notifications
└── widgets/         # Shared widgets
```

## Limitations

- The NGO registration form does not create a login, and the rules only accept it from approved accounts.
- Food photos are shrunk to fit in Firestore, so they are low resolution.
- Every NGO sees all pending donations. They are not matched by distance yet.
- The "meals donated" total assumes 10 meals for each delivered donation.
- The Gemini key is bundled into the app, so a public release needs a backend to protect it.
- Android is the main target. Push notifications do not run on the web.
- Automated tests cover photo results only, not the full donation flow.

## Roadmap

- [ ] Move Gemini calls to a backend so the key is not in the app
- [ ] Create and verify NGO accounts at registration
- [ ] Send each donation to the nearest NGOs first
- [ ] Add tests for the donation flow

## Contributing

Bug reports and small improvements are welcome.

1. Open an issue that describes the problem or idea.
2. Fork the repository and create a branch.
3. Run `flutter analyze` and `flutter test` before you commit.
4. Open a pull request that explains what changed. Add a screenshot for any visual change.

The roadmap is a good place to find a first task.

## Team

- Akshat Mishra
- Param

## License

No license has been chosen yet, so all rights are reserved by the authors.
