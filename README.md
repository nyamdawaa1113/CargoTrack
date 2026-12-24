
# CargoTrack

A Flutter mobile application for managing
and tracking international cargo shipments.

## Technologies

- Flutter
- Dart
- Provider
- go_router
- SQLite (sqflite)
- Firebase

## Project Description

CargoTrack is a cargo tracking application
with two roles:

- User: Register and track personal cargo.
- Admin: Manage all cargo shipments,
  register package weight and update status.

## Development Status

- [x] Flutter project initialized
- [x] Initial welcome screen
- [ ] Authentication
- [ ] User cargo management
- [ ] Admin dashboard
- [ ] Cargo tracking and history
- [ ] Testing

## Author

Student ID: 24B1NUM2158

## AI Usage

ChatGPT is used as a learning assistant
for understanding Flutter concepts,
debugging and development guidance.


## Development Log

### Day 1 — 2026.12.23
- Created a new Flutter project: `CargoTrack`.
- Initialized Git repository and connected it to GitHub.
- Created the initial project structure.
- Added the first welcome screen.
- Created the initial project README.
- Pushed the first commit to GitHub.

### Day 2 — 2026.12.24
- Installed required dependencies: Provider, go_router, SQLite and Firebase packages.
- Created project architecture: Core, Models, Data, Providers, Screens and Widgets.
- Implemented UserModel and UserRole.
- Created a Firebase project and connected it using FlutterFire CLI.
- Enabled Firebase Authentication (Email/Password).
- Created Cloud Firestore database and configured Security Rules.
- Implemented AuthRepository and AuthProvider.
- Created Login and Register screens with input validation.
- Implemented User and Admin roles with protected routing.
- Created and tested the Admin account.
- Verified user registration, login and session persistence.

### Commands Used

```bash
flutter create --org mn.edu.student cargo_track

flutter pub add provider go_router sqflite path firebase_core firebase_auth cloud_firestore

npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
firebase projects:list

flutterfire configure
flutter pub get
flutter analyze
flutter test
flutter run
```

### Technologies Used
- Flutter & Dart
- Firebase Authentication
- Cloud Firestore
- Provider
- go_router
- SQLite (sqflite)
- Git & GitHub


### Day 2 — 2026.12.24 (Continued)

- Implemented Cargo model, status and history.
- Added cargo tracking code validation.
- Implemented automatic pricing (3300 MNT/kg).
- Created Firestore Cargo Repository.
- Implemented user cargo registration and listing.
- Added cargo detail, edit and delete functions.
- Created Admin Dashboard.
- Implemented cargo search and status filtering.
- Added weight registration and automatic price calculation.
- Implemented cargo status transitions.
- Configured Firestore Security Rules.
- Added 17 unit tests and 1 widget test.

### Screenshots

Screenshots are available in the `screenshots/` folder.
