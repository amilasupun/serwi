<p align="center">
  <img src="screenshots/logo.png" width="120" alt="Serwi Logo" />
</p>

<h1 align="center">SERWI</h1>
<p align="center"><b>Restaurant Order Management System</b></p>
<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.9-blue?style=flat-square&logo=flutter" />
  <img src="https://img.shields.io/badge/Firebase-Backend-orange?style=flat-square&logo=firebase" />
  <img src="https://img.shields.io/badge/Android-8.0+-green?style=flat-square&logo=android" />
  <img src="https://img.shields.io/badge/Module-PUSL2023-grey?style=flat-square" />
  <img src="https://img.shields.io/badge/Team-63-black?style=flat-square" />
</p>

---

## About

Serwi is an Android mobile application developed for small and medium-sized restaurants in Sri Lanka. It replaces paper-based order management with a fully digital workflow — restaurant owners manage menus and receive orders through the Flutter app, while customers place orders by scanning a QR code at their table.

| | |
|---|---|
| **Module** | PUSL2023 — Mobile App Development |
| **Platform** | Android 8.0+ (API Level 26) |
| **Backend** | Firebase Auth, Firestore, Storage, FCM |
| **Customer Interface** | HTML / JS — Firebase Hosted |

---

## Features

| Feature | Description |
|---------|-------------|
| Real-time Orders | Orders appear on the owner dashboard within 2 seconds via Firestore snapshot stream |
| Menu Management | Add, edit and delete food items with photos, categories, prices, and descriptions |
| QR Code Ordering | Each restaurant gets a unique QR — customers scan to browse and order |
| Voice Commands | Say "confirm" or "reject" for hands-free order management |
| Vibration Alerts | Device vibrates on new order arrival even when the screen is inactive |
| Customer Web UI | Responsive ordering page with cart, category filters, and real-time status tracking |

---

## Screenshots

### Customer Interface

<p align="center">
  <img src="screenshots/customer_menu_empty.png" width="180" />
  <img src="screenshots/customer_menu_item_added.png" width="180" />
  <img src="screenshots/customer_cart.png" width="180" />
  <img src="screenshots/customer_order_pending.png" width="180" />
  <img src="screenshots/customer_order_confirmed.png" width="180" />
</p>
<p align="center">
  <sub>Menu · Item Added · Cart · Order Pending · Order Confirmed</sub>
</p>

<p align="center">
  <img src="screenshots/owner_login.png" width="180" />
</p>
<p align="center"><sub>Login Screen</sub></p>

### Restaurant Owner App

<p align="center">
  <img src="screenshots/owner_menu_empty.png" width="180" />
  <img src="screenshots/owner_qr_sharing.png" width="180" />
  <img src="screenshots/owner_orders_pending.png" width="180" />
  <img src="screenshots/owner_mic_permission.png" width="180" />
  <img src="screenshots/owner_camera_permission.png" width="180" />
</p>
<p align="center">
  <sub>Menu Tab · QR Sharing · Orders · Mic Permission · Camera Permission</sub>
</p>

<p align="center">
  <img src="screenshots/owner_profile.png" width="180" />
  <img src="screenshots/owner_register.png" width="180" />
  <img src="screenshots/owner_orders_empty.png" width="180" />
  <img src="screenshots/owner_qr_tab.png" width="180" />
  <img src="screenshots/owner_add_menu_item.png" width="180" />
</p>
<p align="center">
  <sub>Profile · Register · Orders Empty · QR Tab · Add Menu Item</sub>
</p>

---

## Tech Stack

| Component | Technology | Role |
|-----------|-----------|------|
| Owner Application | Flutter / Dart | Android app for menu, orders, QR management |
| Customer Interface | HTML / JavaScript / CSS | Browser-based menu and ordering page |
| Authentication | Firebase Auth | Secure owner login and session management |
| Database | Cloud Firestore | Real-time data storage for menus, orders, profiles |
| File Storage | Firebase Storage | Stores food item images uploaded by the owner |
| Push Notifications | Firebase Cloud Messaging | Sends alerts when new orders are placed |
| Hosting | Firebase Hosting | Serves the customer web page |
| QR Generation | qr_flutter ^4.1.0 | Generates unique QR codes per restaurant |
| QR Scanning | mobile_scanner ^7.2.0 | Camera-based QR code scanning |
| Voice Recognition | speech_to_text ^7.3.0 | Voice commands for order confirmation |
| Vibration | vibration ^3.1.8 | Haptic alerts on new order arrival |

---

## Sensor Integration

| Sensor | Package | Justification |
|--------|---------|---------------|
| Camera | `mobile_scanner` | QR code scanning — central to the restaurant identification workflow |
| Microphone | `speech_to_text` | Voice commands ("confirm" / "reject") — useful when hands are occupied |
| Vibration | `vibration` | Haptic alert on new order arrival — works even when screen is inactive |

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.9.2`
- Android Studio or VS Code
- Firebase project configured with `google-services.json`
- Android device or emulator (API Level 26+)

### Installation

```bash
# Clone the repository
git clone https://github.com/amilasupun/serwi.git
cd serwi

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## Architecture

The system consists of three main layers:

1. **Flutter Android App** — Owner-facing: orders, menu, QR code, profile
2. **Firebase Backend** — Firestore, Auth, Storage, FCM, Hosting
3. **Customer Web Page** — Static HTML hosted on Firebase, accessed via QR scan

When a customer scans the QR code, the browser loads the restaurant menu from Firestore. When an order is submitted, a new document is written to the orders subcollection and the Android app receives it instantly via a real-time snapshot listener.

---

## Team 63

| Name | Student ID | Contribution |
|------|-----------|--------------|
| Medagama Gunarathna | 10967150 | Orders & Sensors |
| Amila Hettiarachchi | 10967157 | Customer Web Interface |
| Lekam Hasaranga | 10967152 | QR & Navigation |
| Mahamalage Perera | 10968730 | Menu Management |
| Upasaka Lekamalage | 10965427 | Auth & Security |
| Minula Ranathunga | 10967193 | Backend & Notifications |

---

## Out of Scope

- Online payment processing
- Stock and inventory management
- Multi-branch support
- Kitchen display system
- iOS and cross-platform support
- Customer order history

---

<p align="center">
  <sub>SERWI &nbsp;·&nbsp; Team 63 &nbsp;·&nbsp; PUSL2023 &nbsp;·&nbsp; Plymouth University Partnership</sub>
</p>
