# Parking Admin

[**English**](README.md) | [Español](README.es.md)

> Offline parking management with automatic billing.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![SQLite](https://img.shields.io/badge/SQLite-local-003B57?logo=sqlite&logoColor=white)](https://www.sqlite.org/)

## Overview

A Flutter mobile application for managing a parking lot: vehicle check-in and check-out, automatic billing by vehicle type, invoices, history and revenue reports. The application is fully offline and stores all information in a local SQLite database.

## Features

- Dashboard with active vehicles, completed records and daily revenue.
- Check-in and check-out with automatic charge calculation.
- Configurable vehicle types and rates.
- Filterable history with search by plate or driver.
- Revenue reports by date range and vehicle type.
- Invoice generation and offline operation.

## Tech Stack

- Flutter
- Dart
- SQLite
- Material Design

## Getting Started

### Requirements

- Flutter 3.x
- Android Studio or a connected Android device/emulator

### Installation and run

```bash
flutter pub get
flutter run
```

### Tests and release build

```bash
flutter test
flutter build apk --release
```

## Author

**José Alejandro Loaiza López**

- GitHub: [@jose-alejandro-loaiza-lopez](https://github.com/jose-alejandro-loaiza-lopez)
- University: Universidad Central del Valle del Cauca (UCEVA)

## License

This project is shared for academic and portfolio purposes. No license file is currently included.
