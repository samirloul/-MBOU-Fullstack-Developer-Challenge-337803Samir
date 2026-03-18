# Developer Challenge - Laravel API + Flutter App

Dit repository bevat een Laravel API backend en een Flutter frontend.
Doel: na clone direct lokaal kunnen draaien met realistische demo-data.

## Stack

- Laravel 10 API met Sanctum token auth
- MySQL database
- Flutter app met Provider state management

## Functionaliteiten

- Registreren en inloggen (token-based)
- Taken ophalen en aanmaken
- Taken filteren op zoekterm, status en categorie
- Taakstatus aanpassen tussen pending en completed
- Categorieen ophalen
- Starter data voor snelle demo

## Snelle Start (Clone -> Run)

1. Clone repository
- git clone <jouw-repo-url>
- cd FW

2. Backend starten
- cd laravel-api
- composer install
- Windows: copy .env.example .env
- macOS/Linux: cp .env.example .env
- Maak database task_app in MySQL
- Controleer .env:
  - DB_CONNECTION=mysql
  - DB_HOST=127.0.0.1
  - DB_PORT=3306
  - DB_DATABASE=task_app
  - DB_USERNAME=root
  - DB_PASSWORD=
- php artisan key:generate
- php artisan migrate --seed
- php artisan serve

API draait nu op:
- http://127.0.0.1:8000

3. Frontend starten (nieuwe terminal)
- cd flutter_app
- flutter pub get
- flutter run -d chrome

Als flutter niet in PATH staat:
- C:\src\flutter\bin\flutter.bat pub get
- C:\src\flutter\bin\flutter.bat run -d chrome

## Platform URL gedrag

De app kiest automatisch de juiste API host in de code:
- Web/Chrome: 127.0.0.1:8000
- Android emulator: 10.0.2.2:8000
- Overige platforms: 127.0.0.1:8000

Je hoeft hiervoor niets handmatig aan te passen.

## Demo Flow (voor beoordelaar)

1. Register nieuwe gebruiker
2. Zie starter taken direct in lijst
3. Voeg taak toe met plus-knop
4. Zoek/filter op status/categorie
5. Markeer taak completed/pending

## Troubleshooting

1. Flutter command not found
- Sluit terminal en open opnieuw
- Of gebruik direct C:\src\flutter\bin\flutter.bat

2. Failed to fetch op register/login
- Controleer of backend draait via php artisan serve
- Controleer dat API bereikbaar is op http://127.0.0.1:8000

3. Geen taken gevonden
- Nieuwe users krijgen startertaken bij registratie
- Voor bestaande users: php artisan db:seed --class=StarterTaskSeeder --force

4. php artisan serve geeft fout of exit code 1
- Vaak draait er al een bestaande server op poort 8000
- Stop oude terminal of start op andere poort: php artisan serve --port=8001

## Project Structuur

- flutter_app: Flutter frontend
- laravel-api: Laravel backend

## Productie-opmerking

Dit is een challenge/demo project. Voor productie horen hier nog bij:
- CI checks en tests
- API rate limiting hardening
- secure secret management
- deployment scripts
