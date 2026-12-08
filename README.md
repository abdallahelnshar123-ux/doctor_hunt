# Doctor Hunt 🩺 — Medical Ecosystem

> A production-grade medical appointment booking, schedule management, and clinic discovery platform.  
> Designed to connect patients, doctors, and administrators seamlessly.
<img width="2752" height="1536" alt="doctor_hunt_banner" src="https://github.com/user-attachments/assets/7a21e956-12fa-4047-b942-67b3ac888c49" />

---

## 🎬 Demo Videos

See the app in action — exploring the patient booking flow, doctor workflow, and admin management dashboard:

### 👨‍⚕️ Admin Role
https://github.com/user-attachments/assets/e32f80ce-9f0c-4efa-8d33-7d26984e3ccf

### 🏥 Patient Role
https://github.com/user-attachments/assets/c4f8b86a-c427-4748-9c5d-7b4e003de204

### 🩺 Doctor Role
https://github.com/user-attachments/assets/e30dd4db-60c7-462e-88f7-23147fbafa90

---

## 🧠 What Is Doctor Hunt?

Doctor Hunt is a **comprehensive mobile platform** that connects patients with healthcare professionals, empowers doctors to manage their clinics and schedules, and gives administrators full oversight of the medical directory — all from a single Flutter application.

The platform supports **three distinct user roles** built within the same codebase:

| Role | Who Uses It | Purpose |
|---|---|---|
| **Patient** | Users/Patients | Discover doctors, view clinic locations on maps, book slots, manage favorites, and rate completed visits. |
| **Doctor** | Healthcare Providers | Complete guided onboarding, configure availability & clinic location, and manage daily schedules & appointments. |
| **Admin** | System Managers | Onboard new doctors, manage doctor/patient directories, and monitor appointments across the platform. |

All three roles connect to a **Firebase** backend for real-time data sync, role-based authentication, atomic appointment transactions, and structured database management.

---

## 🏆 Project Highlights

This project was built with a strong focus on clean architecture, type safety, and scalability.

### Core Technical Achievements
- ✅ Designed and implemented a **Feature-First Layered & Clean Architecture** (with `domain/`, `data/`, and `presentation/` separation in core/refactored modules).
- ✅ Enforced strict **Functional Error Handling** across all layers using `dartz` (`Either<Failure, T>`).
- ✅ Implemented **Type-Safe Routing & Role-Based Guards** using `go_router` + `go_router_builder`.
- ✅ Managed complex dependency graphs using **Code-Generated DI** (`get_it` + `injectable`).
- ✅ Built **Atomic Firestore Transactions** for race-free appointment slot booking and doctor rating aggregation.
- ✅ Created a shared **Design System** utilizing atomic typography extensions (`style_atoms.dart`).
- ✅ Integrated a fully **Type-Safe Bilingual Localization** system (English & Arabic) using `slang`.
- ✅ Integrated **Interactive Maps & Geolocation** (`flutter_map`, `geolocator`, `geocoding`) for clinic location picking and navigation.
- ✅ Handled remote media and image processing via the **Cloudinary API**.

---

## ✨ Key Features

### Patient Flow
- 🔍 **Doctor Discovery** — browse popular and top-rated doctors, filter by specialty, and search with Arabic-aware normalization.
- 🗺️ **Clinic Location & Directions** — inspect clinic addresses on an interactive map and launch external navigation.
- 📅 **Appointment Booking & Reviews** — select available time slots, track upcoming/completed/cancelled appointments, and submit star ratings & reviews.
- ❤️ **Favorites & Profile** — save preferred doctors and manage personal profile details.

### Doctor Flow
- 🚀 **Guided Onboarding** — multi-step onboarding wizard for newly added doctors to set up their photo, fee, bio, clinic location, and initial working schedule.
- 🗓️ **Schedule & Availability Management** — filter schedules (Today, Tomorrow, Next 7 Days), configure working days, hours, slot durations, and active status.
- 📋 **Appointment Management** — inspect patient details, update appointment statuses, and view submitted patient reviews.
- 📍 **Clinic Location Picker & Profile** — pick clinic coordinates directly from an interactive map with reverse geocoding and update profile details.

### Admin Flow
- 👨‍⚕️ **Doctor Onboarding** — securely register new doctors with complete profiles and specialties without interrupting the admin session.
- 📝 **Directory & Status Management** — view doctor details, manage active/disabled accounts, and oversee registered patients.
- 📊 **Appointment Oversight & Settings** — monitor platform-wide appointments and manage app language/profile preferences.

---

## 🛠️ Tech Stack

### Mobile — Flutter / Dart

| Layer | Technology | Purpose |
|---|---|---|
| **State Management** | BLoC (`flutter_bloc`) + `flutter_hooks` | Predictable state streams and lightweight local UI state |
| **Navigation** | GoRouter + `go_router_builder` | Type-safe, declarative routing (`@TypedGoRoute`) with role-based redirects |
| **Dependency Injection** | GetIt + Injectable | Code-generated service locator and interface bindings |
| **Localization** | Slang (`slang` + `slang_flutter`) | Type-safe EN/AR i18n JSON translations |
| **Error Handling** | Dartz | Functional error handling (`Either<Failure, T>`) |
| **Maps & Location** | `flutter_map`, `latlong2`, `geolocator`, `geocoding` | Interactive OpenStreetMap clinic picker, preview, and address resolution |
| **Local Storage** | Shared Preferences | Onboarding and locale/session preferences persistence |
| **Image Uploads** | Cloudinary API | Remote image hosting, replacement, and optimization |

### Backend / BaaS — Firebase

| Technology | Purpose |
|---|---|
| **Firebase Auth** | Role-based authentication (Email/Password & Google Sign-In) |
| **Cloud Firestore** | Real-time NoSQL database for users, appointments, slots, and reviews |
| **Firebase Core** | Firebase initialization and multi-app support for admin doctor creation |

---

## 📐 Architecture

### Why Feature-First?

The project uses a **feature-first architecture** combining Clean Architecture (`domain/`, `data/`, `presentation/`) for core and refactored features (such as `auth`, `doctor`, and `admin_doctors_tab`) with pragmatic layered modules. This keeps every role and feature modular, navigable, and scalable.

```text
lib/
 ├── apps/
 │    ├── core/                        # Shared design system & infrastructure
 │    │    ├── constants/              # App-wide constants (FirestoreConstants, errors)
 │    │    ├── data/                   # Core models, session manager, shared services
 │    │    ├── di/                     # GetIt & Injectable configurations
 │    │    ├── exceptions/             # Custom AppException hierarchy & mappers
 │    │    ├── failure/                # Dartz Failure models (ServerFailure, etc.)
 │    │    ├── network/                # Cloudinary network integration
 │    │    ├── router/                 # Type-safe GoRouter setup & role guards
 │    │    ├── theme/                  # AppTheme, AppColors
 │    │    └── widgets/                # Reusable core UI & map/appointment widgets
 │    │
 │    └── features/
 │         ├── patient/                # Patient-facing features
 │         │    ├── home_tab/
 │         │    ├── find_doctors_screen/
 │         │    ├── popular_doctor_screen/
 │         │    ├── doctor_details_screen/
 │         │    ├── select_time_screen/
 │         │    ├── favourite_tab/
 │         │    └── ...
 │         │
 │         ├── doctor/                 # Doctor-facing features
 │         │    ├── data/                # Doctor repository & remote data source
 │         │    ├── domain/              # Doctor repository interface
 │         │    ├── doctor_onboarding_screen/
 │         │    ├── doctor_main_screen/
 │         │    ├── schedule_tab/
 │         │    ├── doctor_avaiability_screen/
 │         │    ├── doctor_profile_screen/
 │         │    └── doctor_settings_tab/
 │         │
 │         ├── admin/                  # Admin-facing features
 │         │    ├── admin_main_screen/
 │         │    ├── admin_doctors_tab/
 │         │    ├── admin_patients_tab/
 │         │    ├── add_doctor_screen/
 │         │    └── ...
 │         │
 │         └── common/                 # Shared across roles
 │              ├── auth/
 │              ├── appointments_management/
 │              ├── clinic_location_picker/
 │              ├── specialties/
 │              ├── choose_role/
 │              └── onboarding/
 │
 ├── generated/                        # Code-generated files (slang i18n, assets, atoms)
 └── main.dart
```

### State Management & Data Pattern

Every feature follows a unidirectional data flow utilizing BLoC and Dartz:

```text
UI (HookWidget / StatefulWidget / StatelessWidget)
  └── BlocBuilder / BlocListener      ← Reacts to state changes
        ├── emit(LoadingState)        ← Shows loaders/shimmers
        ├── emit(ErrorState)          ← Triggers DialogUtils / SnackBarUtils
        └── emit(SuccessState)        ← Renders feature data

BLoC / Cubit (Controller)
  └── Calls Repository                ← Business logic handler
        ├── Awaits Future/Stream<Either<Failure, Data>>
        └── Folds the Either to emit proper State

Repository (Data Layer)
  └── Catches AppExceptions           ← Uses try/catch
        ├── Returns Left(Failure)     ← If an exception occurs
        └── Returns Right(Data)       ← If data source call succeeds

Remote Data Source / Service
  └── Firebase / Cloudinary           ← Throws AppException on fail
```

---

## 🎨 Design System

A customized design system ensures consistency across the app, heavily relying on code generation and extensions:

- **Colors:** Managed via `AppColors` — strictly no hardcoded hex values in UI files.
- **Typography Atoms:** Uses a generated `style_atoms.dart` extension on `BuildContext` (e.g., `context.medium18.white.rubik`) supporting `Rubik`, `Cairo`, and `PlusJakartaSans` across EN/AR locales.
- **Assets:** Type-safe image and icon references generated via `flutter_assets_generator` (e.g., `AppAssets.images.fallbackUserImage.path`).
- **Core Widgets:** Standardized components like `AppScaffold`, `MainAppBar`, `AppContainerWithShadow`, `ClinicLocationPreviewCard`, etc.

---

## 📝 Notes

- This project was developed as a graduation project for the Flutter Internship program at **Code Plus**.
- All architecture decisions, clean code principles, and UI/UX integrations were implemented to meet production-grade standards.
