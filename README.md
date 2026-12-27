# Individual Assignment

## Project Overview
This project is an Individual Assignment developed using Flutter, Laravel REST API, and Firebase. It aims to provide a mobile application with a backend API for managing application data.

## Technologies Used

### Frontend
- Flutter
- Dart
- GetX (State Management)
- HTTP / REST API

### Backend
- Laravel
- PHP
- RESTful API
- SQLite / MySQL

### Firebase
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Messaging (FCM)

## Project Structure

```text
Individual Assignment/
│
├── my_app/              # Flutter Mobile Application
│   ├── lib/
│   ├── android/
│   ├── assets/
│   └── pubspec.yaml
│
├── srd104_api/          # Laravel Backend API
│   ├── app/
│   ├── routes/
│   ├── database/
│   ├── public/
│   └── composer.json
│
└── README.md
```

## Requirements

- Flutter SDK
- Dart SDK
- PHP
- Composer
- Laravel
- Android Studio or VS Code
- Firebase Project

## Installation and Setup

### 1. Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/Individual-Assignment.git
cd Individual-Assignment
```

### 2. Setup Laravel Backend

```bash
cd srd104_api
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve
```

Configure your database settings in the `.env` file before running migrations.

### 3. Setup Flutter Application

Open another terminal:

```bash
cd my_app
flutter pub get
flutter run
``
