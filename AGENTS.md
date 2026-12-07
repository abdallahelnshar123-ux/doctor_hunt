# AGENT GUIDELINES & PROJECT ANALYSIS: DOCTOR_HUNT

Welcome to **Doctor Hunt**! This document serves as the system instructions, architectural overview, and accepted tradeoffs guide for any AI Agent or developer working on this codebase.

> **Source of Truth:** The `/skills` directory is the **authoritative specification** for architectural and coding standards in this project. Whenever a detail here overlaps with a relevant skill (e.g., `clean-architecture-feature`, `firebase-best-practices`, `flutter-hooks`, `slang-i18n`), read and follow that skill strictly.

---

## 1. Project Overview & Technology Stack

**Doctor Hunt** is a mobile application built with Flutter for doctor discovery, appointment booking, clinic mapping, and schedule management. It supports three user roles: **Patient**, **Doctor**, and **Admin**.

* **Language & SDK**: Dart `^3.12.2`, Flutter SDK
* **Architecture**: Feature-First Layered / Clean Architecture (new and refactored features follow `skills/clean-architecture-feature`; legacy modules remain in their existing layered structure unless refactoring is explicitly requested)
* **State Management**: `flutter_bloc` (`^9.1.1`) combined with `flutter_hooks` (`^0.21.3+1`)
* **Dependency Injection**: `get_it` (`^9.2.1`) + `injectable` (`^3.0.0`)
* **Routing**: `go_router` (`^18.1.3`) + `go_router_builder` (`^4.4.0`) using type-safe routes (`@TypedGoRoute`)
* **Localization**: `slang` (`^4.19.0`) + `slang_flutter` using mirrored JSON translation files (`assets/i18n/en.i18n.json`, `assets/i18n/ar.i18n.json`)
* **Backend & Services**: Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`), Cloudinary HTTP uploads (`CloudinaryService`)
* **Maps & Location**: `flutter_map`, `latlong2`, `geolocator`, `geocoding`, `url_launcher`
* **Storage**: `shared_preferences`
* **Error Handling & Functional Utilities**: `dartz` (`Either<Failure, T>`), `equatable`
* **Styling & Assets**: Fonts (`Rubik`, `Cairo`, `PlusJakartaSans`), `AppColors`, generated `style_atoms.dart`, generated `app_assets.dart`
* **Testing Tooling**: `flutter_test`, `bloc_test`, `mocktail` (installed in `dev_dependencies`, currently excluded from default workflow unless requested)

---

## 2. Directory & Module Structure

The application source code lives under `lib/apps`:

```
lib/
├── apps/
│   ├── core/                        # Shared cross-cutting concerns & infrastructure
│   │   ├── constants/               # FirestoreConstants, FirebaseErrorCodes
│   │   ├── data/                    # Shared data services (appointment, image_service, models, session, shared_prefs, user)
│   │   ├── di/                      # Dependency injection setup (di.dart, di.config.dart, firebase_module.dart)
│   │   ├── exceptions/              # AppException hierarchy & firebase_exception_mapper.dart
│   │   ├── extensions/              # context_extensions.dart, failure_extension.dart
│   │   ├── failure/                 # Failure class hierarchy
│   │   ├── mapper/                  # Shared mappers (exception_mapper.dart, rating/review mappers)
│   │   ├── network/cloudinary/      # CloudinaryConfig & CloudinaryService
│   │   ├── presentation/controller/ # Core global BLoCs (user/UserBloc)
│   │   ├── router/                  # Type-safe router definition (app_routes.dart, app_routes.g.dart)
│   │   ├── theme/                   # AppTheme, AppColors
│   │   ├── utils/                   # ArabicSearchUtils, DateFormatterUtils, DialogUtils, MapLauncherUtils, SnackBarUtils, Validators
│   │   └── widgets/                 # Global reusable UI widgets (appointment/, map/, AppScaffold, etc.)
│   │
│   └── features/                    # Feature modules grouped by user role / scope
│       ├── admin/
│       │   ├── add_doctor_screen/
│       │   ├── admin_doctors_tab/
│       │   ├── admin_main_screen/
│       │   ├── admin_patients_tab/
│       │   ├── admin_profile_screen/
│       │   ├── admin_settings_tab/
│       │   ├── appointment_details_screen/
│       │   └── doctor_details_screen/
│       │
│       ├── common/
│       │   ├── appointments_management/
│       │   ├── auth/
│       │   ├── choose_role/
│       │   ├── clinic_location_picker/
│       │   ├── onboarding/
│       │   └── specialties/
│       │
│       ├── doctor/
│       │   ├── data/
│       │   ├── doctor_avaiability_screen/
│       │   ├── doctor_main_screen/
│       │   ├── doctor_onboarding_screen/
│       │   ├── doctor_profile_screen/
│       │   ├── doctor_settings_tab/
│       │   ├── domain/
│       │   ├── schedule_tab/
│       │   └── widget/
│       │
│       └── patient/
│           ├── appointment_details_screen/
│           ├── doctor_details_screen/
│           ├── favourite_tab/
│           ├── find_doctors_screen/
│           ├── home_tab/
│           ├── main_screen/
│           ├── patient_profile_screen/
│           ├── popular_doctor_screen/
│           ├── privacy_policy_screen/
│           ├── select_time_screen/
│           └── settings_tab/
│
├── generated/                       # Code-generated files (DO NOT EDIT MANUALLY)
│   ├── app_assets.dart              # Generated by flutter_assets_generator
│   ├── generate_styles.dart         # Style generator script
│   ├── style_atoms.dart             # Typography & color extensions on BuildContext
│   ├── translations.g.dart          # Slang localization entry point
│   ├── translations_ar.g.dart       # Arabic translations
│   └── translations_en.g.dart       # English translations
│
├── firebase_options.dart            # Firebase auto-generated configuration
└── main.dart                        # Main application entry point
```

### Feature Module Structure Standard
Per `skills/clean-architecture-feature/SKILL.md`, new and refactored features follow Clean Architecture:

```
feature_name/
├── data/
│   ├── dto/                         # DTOs & Firestore serialization
│   ├── mappers/                     # DTO <-> Entity mappers
│   ├── service/                     # External SDK wrappers (if needed)
│   ├── repository/                  # <feature>_repository_impl.dart
│   └── data_source/
│       └── remote/
│           ├── <entity>_remote_data_source.dart
│           └── impl/
│               └── <entity>_remote_data_source_impl.dart
├── domain/
│   ├── entity/                      # Pure Dart entities
│   ├── repository/                  # Abstract <feature>_repository.dart interfaces
│   └── use_case/                    # ONLY when containing real business logic
└── presentation/
    ├── controller/                  # BLoC / Cubit (Event, State, Bloc)
    ├── screens/                     # Screen UI widgets
    └── widgets/                     # Feature-specific sub-widgets
```

> **Legacy Compatibility:** Existing core/legacy modules that use concrete `repo/` and `service/` folders without domain interfaces (e.g., `core/data/appointment/`, `core/data/user/`, `specialties/`) should remain as-is unless an explicit refactoring task targets them.

---

## 3. Mandatory Coding Rules & Conventions

### 3.1 State Management (BLoC + Flutter Hooks)
* **BLoC / Cubit**:
  * Business logic MUST live in BLoCs/Cubits inside `presentation/controller/`.
  * All BLoCs MUST be annotated with `@injectable` or `@lazySingleton`.
  * All Events and States MUST extend `Equatable` and implement `props`.
* **UI & Widget State (`skills/flutter-hooks/SKILL.md`)**:
  * Use `HookWidget` **ONLY** when the widget directly calls at least one hook in `build` (e.g., `useTextEditingController`, `useMemoized`, `useValueNotifier`, `useRef`, `useState`, `useEffect`) **AND** does **NOT** use `setState` internally.
  * **StatefulWidget Rule**: Any widget that uses `setState` internally—whether for simple UI toggles (like password obscurity) OR alongside controllers/focus nodes (e.g., `ReviewInputWidget` managing `starRating`)—MUST remain a standard `StatefulWidget` with explicit `dispose()`.
  * Widgets with no local state or hooks MUST remain `StatelessWidget`.
  * Use `useValueNotifier` with `ValueListenableBuilder` for isolated rebuilds, `useMemoized` for `GlobalKey`s/heavy objects, `useRef` for non-rebuilding mutable buffers, and `useMemoized` + `useEffect` for external controllers requiring manual `dispose()`.
  * Use `BlocBuilder`, `BlocListener`, or `BlocConsumer` to react to BLoC state changes.

### 3.2 Dependency Injection (GetIt + Injectable)
* **Annotations**:
  * In Clean Architecture modules: register repository/data-source implementations against their domain/abstract interface (e.g., `@LazySingleton(as: DoctorRepository)` / `@Injectable(as: AuthRemoteDataSource)`).
  * In existing concrete-repo modules: annotate the concrete class directly with `@lazySingleton` or `@injectable`.
  * BLoCs: `@injectable` (or `@lazySingleton` only for app-wide persistent state like `UserBloc` / `AuthBloc` if already configured).
* **Initialization**: Configured in `lib/apps/core/di/di.dart`.
* **Rule**: NEVER instantiate dependencies manually inside BLoCs or UI screens; retrieve via `getIt<T>()` or constructor injection.

### 3.3 Routing & Navigation (GoRouter Builder)
* Routes are defined in `lib/apps/core/router/app_routes.dart` using type-safe `@TypedGoRoute`.
* Each route class extends `GoRouteData` and implements `build(BuildContext context, GoRouterState state)`.
* Route navigation MUST use the type-safe `.go(context)` or `.push(context)` methods generated by `go_router_builder`.
* Role-based access and onboarding redirects are centralized in `appRouter` inside `app_routes.dart`.

### 3.4 Localization (`skills/slang-i18n/SKILL.md`)
* **NO Hardcoded User-Visible Strings**: All UI and user-facing error text MUST reside in `assets/i18n/en.i18n.json` and be mirrored in `assets/i18n/ar.i18n.json`.
* Keys in `.i18n.json` files MUST use `snake_case`, and linked translations (`@:key`) MUST use `camelCase` paths (e.g., `@:core.common.saveChanges`).
* Access localized strings in Dart using the global getter `t`.
* **Execution Rule**: NEVER run `build_runner` for slang translations. Always run:
  ```bash
  dart run slang
  dart run slang analyze --full
  ```

### 3.5 Error Handling, Firebase & Functional Architecture (`skills/firebase-best-practices/SKILL.md`)
* Use `dartz` `Either<Failure, T>` for all Repository (and UseCase, if any) return types (`Left(Failure)` vs `Right(T)`).
* **Use Cases are STRICTLY OPTIONAL:** Avoid bridge/pass-through UseCases. BLoCs should call Repositories directly unless real business logic, validation, or multi-repo orchestration is required.
* **Zero UI Leakage**: NEVER import `translations.g.dart`, `t`, `BuildContext`, or `Material` inside Data or Domain layers.
* **Exception -> Failure -> Localized Message**:
  * Data sources/services catch SDK errors (`FirebaseAuthException`, `FirebaseException`) via `.toAuthAppException()` / `.toFirestoreAppException()` and throw strongly-typed `AppException` subclasses (no raw `e.toString()` or untranslated `e.message` exposed to the user).
  * Repositories catch `AppException` and map to `Failure` instances.
  * Presentation layer maps `Failure` to user-facing text strictly via `failure.toLocalizedMessage()` (`FailureLocalizationX`).
  * `CancelledByUserFailure` MUST be handled silently (stop loading without showing error dialogs or forcing logout).
* **Atomic Firestore Writes & App Lifecycle**:
  * Use `runTransaction` when writes depend on current reads (e.g., booking slots, submitting reviews & updating rating aggregates). Use `WriteBatch` for independent multi-document writes.
  * Always delete secondary `FirebaseApp` instances in a `finally` block (`await secondaryApp?.delete()`).
  * Always `await` secondary auth calls (e.g., `logout()`).

### 3.6 Styling, Typography & Assets
* **Colors**: Use `AppColors` constants defined in `lib/apps/core/theme/app_colors.dart`.
* **Typography**: Use the style atom extensions on `BuildContext` (e.g., `context.medium18.white.rubik`, `context.light16.textSecondary.rubik`).
* **Assets**: Use `AppAssets` for referencing asset paths (e.g., `AppAssets.images.fallbackUserImage.path`).

### 3.7 Data Backend (Firestore & Cloudinary)
* Use `FirestoreConstants` (`lib/apps/core/constants/firestore_constants.dart`) for Firestore collection names and field keys.
* Cloudinary image upload operations MUST go through `CloudinaryService`.

---

## 4. Code Generation Commands

```bash
# 1. Generate DI (di.config.dart) and Router (app_routes.g.dart)
dart run build_runner build --delete-conflicting-outputs

# 2. Generate and verify Slang localization files (never via build_runner)
dart run slang
dart run slang analyze --full

# 3. Generate asset paths (when assets change)
dart run flutter_assets_generator
```

---

## 5. Accepted Tradeoffs & Architectural Decisions (التنازلات والقرارات المعمارية المعتمدة)

The following project-wide decisions are explicitly approved so agents do not re-propose or override them unless the user asks to revisit them:

1. **Client-Only Firebase (No Cloud Functions)**:
   * There are no Cloud Functions in the backend. Access control, schema validation, and integrity rules are enforced via `firestore.rules`, while atomic read-modify-write flows (slot locking, review rating updates) use client-side Firestore `runTransaction`.
2. **Logical Deletion via `disabled: true`**:
   * Admins deactivate doctors and patients via `disabled: true` (soft delete). Cross-user Firebase Auth deletion (`deleteDoctor`) is intentionally removed and not supported from the client.
3. **Intentional Denormalization**:
   * `AppointmentDto` embeds `patient` and `doctor` summaries to reduce Firestore reads across appointment lists. Meanwhile, doctor reviews are stored in the `/users/{doctorId}/reviews` subcollection with aggregate counters (`rating`, `reviews_count`, `total_rating_sum`) on the doctor document (`RatingDto.toFireStore()` intentionally does not write a `reviews` array).
4. **Client-Side Search & Filtering (No Cursor Pagination Currently)**:
   * Doctor/patient lists and admin statistics rely on fetching the dataset and applying local filtering and Arabic-aware search (`ArabicSearchUtils`) without Firestore cursor pagination in the current scope.
5. **Non-Store Development Configurations**:
   * Current client Cloudinary configuration, debug signing for release builds in `android/app/build.gradle.kts`, and deferred non-critical UI polish items remain as-is for the current development phase.
6. **Phone Number Validation Scope**:
   * `Validators.phone` validates Egyptian local phone numbers (`^[0-9]{10,15}$` after `trim()`, without a leading `+`).
7. **Postponed RTL & Line-Height Adjustments**:
   * Full RTL mirroring (`EdgeInsetsDirectional`, icon flipping, third-party widget RTL checks) and typography line-height tuning remain postponed as documented in `POSTPONED_RTL_AND_LAYOUT.md`.

---

## 6. Core Agent Behavior: Skills System

Before executing any task, you MUST inspect the `skills/` directory to see if a relevant skill exists (e.g., `clean-architecture-feature`, `firebase-best-practices`, `flutter-hooks`, `slang-i18n`, `build-ui`, `flutter-map-integration`, `flutter-env-secrets`, etc.). If a relevant skill exists, read its `SKILL.md` first and follow its instructions strictly.

---

## 7. Workflow Checklist for Agents Adding Features or Modifications

When assigned a feature or modification task:

1. **Domain & Data Layers** (per `skills/clean-architecture-feature` & `skills/firebase-best-practices`):
   * Define Entities and abstract Repository interface in `domain/` (and UseCases ONLY if real business logic exists).
   * Create/update DTOs, Mappers, Remote/Local DataSources (`interface` + `impl/`), and Repository implementation returning `Either<Failure, T>`.
   * Wrap Firebase/external SDK calls cleanly via `AppException` without importing UI/localization packages.
2. **Presentation Controller**:
   * Create BLoC, Events (`Equatable`), and States (`Equatable`) annotated with `@injectable`.
   * Map `Failure` to localized messages in Presentation via `failure.toLocalizedMessage()`.
3. **Routing & DI**:
   * Define type-safe routes in `app_routes.dart` with `@TypedGoRoute` and guard role access if needed.
   * Run `dart run build_runner build --delete-conflicting-outputs`.
4. **Localization**:
   * Add keys in `snake_case` to both `assets/i18n/en.i18n.json` and `assets/i18n/ar.i18n.json`.
   * Run `dart run slang` and `dart run slang analyze --full`.
5. **Presentation UI** (only when UI changes are requested):
   * Follow `skills/flutter-hooks/SKILL.md` (`HookWidget` vs `StatefulWidget` vs `StatelessWidget`).
   * Use style atoms, `AppColors`, `AppAssets`, `DialogUtils`, and `SnackBarUtils`.

---

## 8. Agent Operational Rules & Constraints

* **Branching**: Do NOT create a new branch unless the user explicitly tells you to do so.
* **Committing**: Do NOT commit any changes unless the user explicitly tells you to do so.
* **Pushing**: Do NOT push code unless the user explicitly tells you to do so.
* **Testing**: Do NOT build, write, or run tests unless the user explicitly tells you to do so.
* **UI Construction/Modification**: Do NOT build or modify UI (User Interface) components unless the user explicitly tells you to do so.
* **No Hardcoded Text**: There must be NO hardcoded user-visible text. You MUST use `slang` (`assets/i18n/en.i18n.json` + `ar.i18n.json`).
* **README.md**: Do NOT read or modify the `README.md` file unless the user explicitly tells you to do so.
* **Updating Guidelines**: Do NOT update `AGENTS.md` for routine tasks. Only update it for major architectural/system rule changes or when explicitly requested by the user.
