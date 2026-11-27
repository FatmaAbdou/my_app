# my_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Presence is stored in Firebase Realtime Database because it supports real-time updates and `onDisconnect()`, which automatically marks users offline when their connection is lost, while Firestore stores reader profiles because they are structured records that can be queried and sorted.

The Firestore rule `request.auth.uid == userId` prevents traveler A from editing traveler B's profile; without this condition, A could modify another user's profile, including their name and other profile information.