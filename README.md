# 🏛️ ATHÉNAÏA — Stock & Order Management System

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)

A cross-platform **stock and order management application** with role-based access control, built with a **Flutter** frontend and a **Flask + MySQL** REST API backend. Designed for managing equipment stock, orders and validation workflows in an educational institution.

> 🎓 Built during my Full-Stack Developer internship at École Supérieure de Technologie — Guelmim (2025)

---

## ✨ Features

- 🔐 **Role-based access** — three user roles with dedicated dashboards:
  - **Professor** — browse the equipment catalog and place orders
  - **Manager** — validate/reject pending orders, manage articles, submit special requests, track KPIs
  - **Director** — global dashboard with statistics and reports
- 📦 **Stock management** — article catalog with live stock levels, automatically decremented on order
- ✅ **Order validation workflow** — pending → accepted / rejected, with status tracking
- 📊 **Analytics dashboards** — orders per month, most requested items, acceptance rates (fl_chart visualizations)
- 📱 **Cross-platform** — one Flutter codebase for Android, iOS, Web and Windows

## 🏗️ Architecture

```
athenaia/
├── lib/                      # Flutter app (Dart)
│   ├── main.dart
│   ├── LoginPage.dart        # Authentication & role routing
│   ├── user_home.dart        # Professor: catalog & orders
│   ├── manager_dashboard.dart# Manager: validation, articles, KPIs
│   ├── director_dashboard.dart
│   ├── ValiderCommandesPage.dart
│   ├── api_service.dart      # HTTP client for the REST API
│   └── ...
├── backend/
│   ├── app.py                # Flask REST API (20 endpoints)
│   ├── schema.sql            # MySQL schema + demo data
│   ├── requirements.txt
│   └── .env.example          # Database configuration template
├── android/ ios/ web/ windows/ ...   # Flutter platform targets
└── pubspec.yaml
```

**Data flow:** Flutter UI → HTTP (`api_service.dart`) → Flask REST API → MySQL

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- Python 3.10+
- MySQL server (e.g. XAMPP / WAMP)

### 1. Database

```bash
mysql -u root -p < backend/schema.sql
```

This creates the `stock` database with demo data, including three demo accounts (`director`, `manager`, `professor` — password `demo123`).

### 2. Backend (Flask API)

```bash
cd backend
pip install -r requirements.txt
python app.py
```

The API runs on **http://127.0.0.1:8000**. Database credentials can be customized via environment variables (see `.env.example`).

### 3. Frontend (Flutter)

```bash
flutter pub get
flutter run
```

Select your target device (Chrome, Windows, Android emulator...).

## 📡 Main API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/login` | Authenticate a user, returns id + role |
| GET | `/articles` | List all articles with stock |
| POST | `/orders` | Place an order (auto-decrements stock) |
| GET | `/commands_to_validate` | Count of pending orders |
| PUT | `/orders/<id>/status` | Accept / reject an order |
| GET | `/commands_per_month` | Orders per month (analytics) |
| GET | `/most_requested_item` | Most ordered article |
| GET | `/commands_report` | Full orders report with user & item |
| POST | `/special_requests` | Manager submits a special request |

## 🔮 Future Improvements

- [ ] Hash passwords (bcrypt) instead of plain-text storage
- [ ] Centralize all API URLs in `api_service.dart` (some pages still hardcode the base URL)
- [ ] JWT-based session management
- [ ] Add image upload for articles
- [ ] Unit & widget tests

## 👩‍💻 Author

**Najat Oudaoud Ouhmou** — Engineering student @ ENSIASD Taroudant (Data Science, Big Data & AI)

- GitHub: [@najato8](https://github.com/najato8)
- LinkedIn: [najat-oudaoud-ouhmou](https://www.linkedin.com/in/najat-oudaoud-ouhmou/)
