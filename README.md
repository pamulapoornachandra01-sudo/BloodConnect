# Blood Connect

## 🩸 Premium Blood Donor App

Blood Connect is a premium Android application that digitizes and streamlines the blood donation lifecycle. It connects voluntary blood donors, patients/receivers, blood banks, and administrators on a single real-time platform — eliminating the delays, manual errors, and communication gaps of traditional blood management systems.

The app is built with a **"serious luxury"** design language: deep blacks, blood-red accents, glassmorphism cards, and smooth micro-animations. Every interaction is fast, purposeful, and visually premium — because lives depend on speed.

## 🛠️ Tech Stack

| Layer | Technology | Version / Notes |
|-------|-----------|-----------------|
| UI Framework | Flutter | 3.x, Material 3 |
| Language | Dart | 3.x |
| State Management | Riverpod | flutter_riverpod ^2.x |
| Navigation | GoRouter | go_router ^13.x |
| Auth | Firebase Phone Auth | firebase_auth ^4.x |
| Database | Cloud Firestore | cloud_firestore ^4.x |
| Storage | Firebase Storage | firebase_storage ^11.x |
| Local Storage | flutter_secure_storage | Tokens, user ID |
| FP Utilities | fpdart | Either, Option types |
| Animations | flutter_animate | ^4.x |
| Fonts | google_fonts | Playfair Display, DM Sans, JetBrains Mono |
| Loading States | shimmer | ^3.x — skeleton screens |
| Equality | equatable | Model comparisons |

## 🏗️ Architecture

### Folder Structure
```
lib/
├── core/
│   ├── constants/
│   ├── router/
│   └── errors/
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── blood_requests/
│   ├── profile/
│   ├── notifications/
│   └── verification/
├── rbac/
└── shared/
```

### State Management Pattern
All state is managed via Riverpod providers:
- `FutureProvider` for async data fetches
- `StateNotifierProvider` for mutable state with actions
- `Provider` for services

### Navigation Architecture
GoRouter with role-based redirect logic:
- Unauthenticated → /login
- Unverified donors/receivers → /verification-pending
- Verified users → role-based dashboard

## 🎯 Key Features

### User Roles & Permissions
- **Donor**: Toggle availability, browse requests, pledge to donate, view donation history
- **Receiver**: Post blood requests, view own requests, contact pledged donors
- **Verifier**: Review pending users, approve/reject with reason, view submission docs
- **Admin**: View all users, ban/unban, view platform stats, manage requests
- **SuperAdmin**: All admin permissions + manage admin accounts, full data access

### Core Functionality
- Real-time blood request posting and browsing
- Document upload and verification system
- Interactive donor availability toggle
- Urgent request highlighting with pulse animations
- Pledge system with visual feedback animations
- Admin dashboard with user management and stats
- Notification center with read/unread states
- Profile management with verification status display

### Technical Highlights
- Firebase Phone Auth for secure OTP verification
- Firestore real-time database for live data sync
- Role-based access control (RBAC) enforced at both app and database levels
- Secure token storage using flutter_secure_storage
- Comprehensive Firestore security rules
- Offline persistence with automatic sync
- Performance optimized with pagination and image compression

## 📱 Screens

| Screen | Route | Role Access | Priority |
|--------|-------|-------------|----------|
| Splash | `/splash` | All | P0 |
| Login | `/login` | Unauthenticated | P0 |
| Register | `/register` | Unauthenticated | P0 |
| Role Selection | `/role-selection` | New users | P0 |
| Verification Upload | `/verification-upload` | donor, receiver | P0 |
| Verification Pending | `/verification-pending` | donor, receiver (unverified) | P0 |
| Donor Dashboard | `/donor-dashboard` | donor | P0 |
| Receiver Dashboard | `/receiver-dashboard` | receiver | P0 |
| Admin Dashboard | `/admin-dashboard` | admin, superAdmin | P0 |
| Verifier Dashboard | `/verifier-dashboard` | verifier | P0 |
| Blood Requests List | `/blood-requests` | donor, receiver | P0 |
| Blood Request Detail | `/blood-request/:id` | donor, receiver | P0 |
| Post Blood Request | `/post-request` | receiver | P0 |
| My Requests | `/my-requests` | receiver | P0 |
| Profile | `/profile` | All authenticated | P0 |
| Edit Profile | `/edit-profile` | All authenticated | P1 |
| Notifications | `/notifications` | All authenticated | P1 |
| Verification Review | `/verification-review/:uid` | verifier | P0 |

## 🎨 Design System

### Color Palette
- **Background**: `#0A0A0A` (deep black)
- **Surface**: `#141414` (modal backgrounds)
- **Card**: `#1A1A1A` (glassmorphism cards)
- **Accent**: `#E53935` (blood red for CTAs)
- **Success**: `#00C853` (verified status)
- **Text Primary**: `#FFFFFF`
- **Text Secondary**: `#888888`

### Typography
- **Display/Headlines**: Playfair Display (Bold)
- **Body/UI**: DM Sans (Regular/Medium)
- **Monospace/Data**: JetBrains Mono

### Animations
- Page transitions: Fade + slide (150ms)
- List items: Staggered fade-in
- Pledge button: Ripple → checkmark morph
- Urgent badge: Slow pulse glow
- Availability toggle: Spring animation

## 🔒 Security & Privacy

- All sensitive data stored in `flutter_secure_storage`
- Firestore rules enforce role-based data access at server level
- OTP verification required for all new accounts
- Banned users receive authentication blocked errors
- Document uploads for verification with secure storage
- Role-based access control throughout the application

## 📱 Platform Support
- Android (Primary target)
- iOS (Compatible)
- Web (Compatible)
- Desktop (Linux, macOS, Windows - Experimental)

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x or higher)
- Dart SDK (3.x or higher)
- Firebase account
- Git

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/pamulapoornachandra01-sudo/BloodConnect.git
   ```
2. Navigate to the project directory:
   ```bash
   cd BloodConnect/blood_connect
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Configure Firebase:
   - Create a Firebase project
   - Add Android/iOS apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate directories
5. Run the app:
   ```bash
   flutter run
   ```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For support, please open an issue in the GitHub repository or contact the development team.

---

© 2025 INQ Studios — Blood Connect v1.0 — All rights reserved