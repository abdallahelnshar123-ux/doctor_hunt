---
name: firebase-best-practices
description: Comprehensive enterprise guide for integrating Firebase (Authentication, Cloud Firestore, Firebase Storage, and Google Sign-In) into Flutter applications following Clean Architecture. Covers atomic writes (WriteBatch vs Transactions), Subcollections vs Root Collections, Security Rules, Zero-Data-Leak error handling, strongly-typed exceptions, and presentation-only localization.
---

# 🔥 Enterprise Firebase & Flutter Architecture Standards

This skill serves as the **definitive architectural and engineering guide** for integrating Firebase into production-grade Flutter applications following Clean Architecture. It is designed to be reusable across any Flutter project while referencing battle-tested patterns from production implementations.

---

## 📑 Table of Contents
1. [Clean Architecture Boundaries & Layer Responsibilities](#-1-clean-architecture-boundaries--layer-responsibilities)
2. [Centralized Error Handling & Zero-Data-Leak Architecture](#-2-centralized-error-handling--zero-data-leak-architecture)
3. [Firebase Authentication & Social Sign-In Patterns](#-3-firebase-authentication--social-sign-in-patterns)
4. [Firestore Data Modeling: Root Collections vs. Subcollections](#-4-firestore-data-modeling-root-collections-vs-subcollections)
5. [Atomic Writes: WriteBatch vs. Transactions](#-5-atomic-writes-writebatch-vs-transactions)
6. [Firestore Security Rules: Principles & Production Templates](#-6-firestore-security-rules-principles--production-templates)
7. [Streams, Pagination & Real-time Listeners](#-7-streams-pagination--real-time-listeners)
8. [Cross-Project Implementation Guide & Step-by-Step Blueprint](#-8-cross-project-implementation-guide--step-by-step-blueprint)
9. [Verification Checklist](#-9-verification-checklist)

---

## 🏗️ 1. Clean Architecture Boundaries & Layer Responsibilities

```mermaid
flowchart TD
    subgraph DataLayer ["Data Layer (Platform & SDK Operations)"]
        DS["RemoteDataSource / Service"] -->|Throws| AE["AppException (Enums / Error Keys)"]
        Repo["Repository Implementation"] -->|Catches AppException & maps via| EM["ExceptionMapper -> Failure"]
    end

    subgraph DomainLayer ["Domain Layer (Business Logic - Pure Dart)"]
        RepoInt["Repository Interface"]
        Entities["Domain Entities"]
        Failures["Failure Class Hierarchy"]
        UseCases["Use Cases (Optional: Logic only)"]
    end

    subgraph PresentationLayer ["Presentation Layer (UI & State Management)"]
        Bloc["Bloc / Cubit"] -->|Translates Failure via| FL["FailureLocalization Extension"]
        FL --> UI["Screens / Dialogs / SnackBars (User Language)"]
    end

    DataLayer --> DomainLayer
    PresentationLayer --> DomainLayer
```

### 🚫 The Three Golden Prohibitions (Zero UI Leakage)
1. **No UI or Localization in Data/Domain Layers**: Never import `translations.g.dart`, slang `t`, `BuildContext`, or `Material` packages into services, data sources, repositories, or entities.
2. **No Technical Details Leaked to Domain/UI**: Never pass raw `e.toString()`, Firebase error codes (e.g. `[cloud_firestore/permission-denied]`), or untranslated English SDK messages (`e.message`) to `Failure` or UI widgets.
3. **Keep Repositories Abstracted**: In Clean Architecture, repositories are defined as abstract contracts (`interface`) in the `domain` layer and implemented in the `data` layer (`impl`).

---

## 🛡️ 2. Centralized Error Handling & Zero-Data-Leak Architecture

### 2.1 Centralized Firebase Error Constants
Never sprinkle magic strings like `'user-not-found'` throughout your code. Consolidate them in a core constant file (e.g. `lib/core/constants/firebase_error_codes.dart`):

```dart
abstract final class FirebaseAuthCodes {
  static const String invalidCredential = 'invalid-credential';
  static const String userNotFound = 'user-not-found';
  static const String wrongPassword = 'wrong-password';
  static const String emailAlreadyInUse = 'email-already-in-use';
  static const String weakPassword = 'weak-password';
  static const String userDisabled = 'user-disabled';
  static const String networkRequestFailed = 'network-request-failed';
  static const String tooManyRequests = 'too-many-requests';
  static const String operationNotAllowed = 'operation-not-allowed';
  
  // Google / Apple / Popup Cancellation & Abort Codes
  static const String webUserInteractionFailed = 'web-user-interaction-failed';
  static const String popupClosedByUser = 'popup-closed-by-user';
  static const String cancelled = 'cancelled';
  static const String signInCanceled = 'sign_in_canceled';
  static const String signInCancelled = 'sign_in_cancelled';
}

abstract final class FirestoreCodes {
  static const String permissionDenied = 'permission-denied';
  static const String unavailable = 'unavailable';
  static const String notFound = 'not-found';
  static const String alreadyExists = 'already-exists';
  static const String deadlineExceeded = 'deadline-exceeded';
  static const String resourceExhausted = 'resource-exhausted';
  static const String cancelled = 'cancelled';
}
```

### 2.2 Strongly-Typed Domain Exceptions
Define high-level, strongly-typed exceptions in `core/exceptions/app_exceptions.dart`:
```dart
sealed class AppException implements Exception {
  final String message;
  final int statusCode;
  const AppException({required this.message, required this.statusCode});
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException({super.message = 'invalid_credentials', super.statusCode = 401});
}

class EmailAlreadyInUseException extends AppException {
  const EmailAlreadyInUseException({super.message = 'email_already_in_use', super.statusCode = 409});
}

class PermissionDeniedException extends AppException {
  const PermissionDeniedException({super.message = 'permission_denied', super.statusCode = 403});
}

class AlreadyExistsException extends AppException {
  const AlreadyExistsException({super.message = 'already_exists', super.statusCode = 409});
}

class CancelledByUserException extends AppException {
  const CancelledByUserException({super.message = 'cancelled_by_user', super.statusCode = 499});
}
```

### 2.3 Single-Line Extension Mappers
Map Firebase SDK exceptions cleanly with extension methods on `FirebaseAuthException` and `FirebaseException`:

```dart
extension FirebaseAuthExceptionX on FirebaseAuthException {
  AppException toAuthAppException() {
    switch (code) {
      case FirebaseAuthCodes.invalidCredential:
      case FirebaseAuthCodes.userNotFound:
      case FirebaseAuthCodes.wrongPassword:
        return const InvalidCredentialsException();
      case FirebaseAuthCodes.emailAlreadyInUse:
        return const EmailAlreadyInUseException();
      case FirebaseAuthCodes.weakPassword:
        return const WeakPasswordException();
      case FirebaseAuthCodes.tooManyRequests:
        return const TooManyRequestsException();
      case FirebaseAuthCodes.networkRequestFailed:
        return const NetworkException(message: 'no_internet');
      case FirebaseAuthCodes.webUserInteractionFailed:
      case FirebaseAuthCodes.popupClosedByUser:
      case FirebaseAuthCodes.cancelled:
      case FirebaseAuthCodes.signInCanceled:
      case FirebaseAuthCodes.signInCancelled:
        return const CancelledByUserException();
      default:
        return ServerException(message: message ?? 'server_error');
    }
  }
}

extension FirestoreExceptionX on FirebaseException {
  AppException toFirestoreAppException() {
    switch (code) {
      case FirestoreCodes.permissionDenied:
        return const PermissionDeniedException();
      case FirestoreCodes.unavailable:
      case FirestoreCodes.deadlineExceeded:
        return const NetworkException(message: 'no_internet');
      case FirestoreCodes.notFound:
        return const NotFoundException();
      case FirestoreCodes.alreadyExists:
        return const AlreadyExistsException();
      case FirestoreCodes.cancelled:
        return const CancelledByUserException();
      default:
        return ServerException(message: message ?? 'server_error');
    }
  }
}
```

---

## 👤 3. Firebase Authentication & Social Sign-In Patterns

### 3.1 Treating User Cancellation as Normal Flow (UX Pattern)
When a user clicks "Sign In with Google" or "Sign In with Apple" and then closes the popup or taps outside, this is **deliberate user choice, not an application error**.
- **Data Source**: Catches the cancellation code and throws `CancelledByUserException()`.
- **Repository**: Maps it to `CancelledByUserFailure()`.
- **State Management (Bloc/Cubit)**:
  - ❌ **NEVER** emit an error dialog.
  - ❌ **NEVER** emit `UserUnauthenticatedState` (which triggers route redirection).
  - ✅ **EMIT** `AuthInitial()` to quietly dismiss the loading indicator and stay on the screen.

```dart
result.fold(
  (failure) {
    if (failure is CancelledByUserFailure) {
      // Quietly stop loading indicator without showing error or redirecting
      emit(AuthInitial());
      return;
    }
    // Genuine error: display translated message
    emit(AuthErrorState(failure.toLocalizedMessage()));
  },
  (user) {
    _sessionManager.updateUser(user);
    emit(AuthSuccessState(user));
  },
);
```

### 3.2 Proper Awaiting of Secondary Auth Actions
Always `await` calls like `logout()`, `reload()`, or token refresh to prevent session race conditions:
```dart
// ❌ WRONG: Unawaited future causes session race conditions
if (user.isDisabled) {
  _authRepository.logout();
  return Left(UnauthorizedFailure('account_disabled'));
}

// ✅ CORRECT:
if (user.isDisabled) {
  await _authRepository.logout();
  return Left(UnauthorizedFailure('account_disabled'));
}
```

### 3.3 Secondary Firebase App for Administrative User Creation
When an Admin creates accounts (e.g. creating staff, doctors, or agents) without signing out their current session, create a temporary secondary Firebase App:
```dart
Future<String> createSecondaryUser({
  required String email,
  required String password,
}) async {
  FirebaseApp? secondaryApp;
  try {
    secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryAccountCreationApp',
      options: Firebase.app().options,
    );
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
    final cred = await secondaryAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user!.uid;
  } on FirebaseAuthException catch (e) {
    throw e.toAuthAppException();
  } finally {
    // ALWAYS delete the secondary app to prevent resource leaks
    await secondaryApp?.delete();
  }
}
```

---

## 🗄️ 4. Firestore Data Modeling: Root Collections vs. Subcollections

Deciding between a **Root Collection** and a **Subcollection** is one of the most critical architecture decisions in Firestore.

```mermaid
flowchart TD
    A["Does data strictly belong to a parent document?"]
    A -- No --> Root["Root Collection (e.g. /users, /specialties)"]
    A -- Yes --> B["Do you ever need to query across ALL parents easily?"]
    B -- Yes: Aggregate Querying needed --> RootWithRef["Root Collection with Parent ID reference (e.g. /appointments where doctorId == x)"]
    B -- No: Scoped purely to parent --> Sub["Subcollection (e.g. /users/{id}/notifications, /orders/{id}/items)"]
```

### 4.1 When to Use Subcollections (`/parents/{id}/children/{childId}`)
Use Subcollections when:
1. **Ownership is Strict & Exclusive**: A child document has zero meaning outside its parent (e.g. `/users/{userId}/addresses/{addressId}`).
2. **Independent Security Rules**: You want rules that cleanly mirror parent access (e.g., a user can only read/write their own subcollection).
3. **Data Growth Exceeds Document Limit (1 MB)**: When a list of sub-items (e.g., chat messages, order items, audit logs) grows unbounded, never keep them in a document array; use a subcollection.

```dart
// Accessing a Subcollection:
Future<void> addNotification({
  required String userId,
  required Map<String, dynamic> data,
}) async {
  try {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e) {
    throw e.toFirestoreAppException();
  }
}
```

### 4.2 When to Use Root Collections with References (`/items` with `parentId`)
Use Root Collections when:
1. **Cross-Parent Querying is Common**: You need to query items regardless of who owns them (e.g. querying all appointments for a date, search across all products across multiple stores).
2. **Complex Filtering & Indexing**: Root collections allow easier compound indexing without needing `Collection Group` queries.
3. **Many-to-Many Relationships**: E.g. Doctors and Patients linked via Appointments. Storing appointments at the root `/appointments` with fields `doctorId` and `patientId` allows both doctors and patients to query their respective appointments efficiently.

### 4.3 Collection Group Queries
If you use subcollections but occasionally need to query across all of them (e.g., find all `reviews` across all `doctors`), use a **Collection Group Query**:
```dart
Stream<List<ReviewDto>> getAllReviewsQuery() {
  return _firestore
      .collectionGroup('reviews')
      .where('rating', isGreaterThanOrEqualTo: 4)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => ReviewDto.fromDoc(doc)).toList())
      .handleError((e) {
        if (e is FirebaseException) throw e.toFirestoreAppException();
        throw UnexpectedException(message: e.toString());
      });
}
```
> [!IMPORTANT]
> Collection Group queries require creating an explicit **Collection Group Index** in the Firebase Console.

---

## ⚡ 5. Atomic Writes: WriteBatch vs. Transactions

Firestore provides two mechanisms for atomic updates where either **all operations succeed, or none do**.

| Feature | `WriteBatch` (Batch Writes) | `runTransaction` (Transactions) |
| :--- | :--- | :--- |
| **Primary Purpose** | Performing multiple writes simultaneously without reading first. | Read data, calculate/validate, then write based on that data. |
| **Read Operations** | ❌ No reads allowed inside the batch. | ✅ Reads are required before any writes. |
| **Concurrency / Retries**| Fast, one-shot network operation. | Automatically retries if another client edits the read document before commit. |
| **Max Operations** | Up to 500 documents per batch. | Up to 500 documents, subject to contention. |
| **Best Used For** | Bulk inserts, multi-table sync, deleting child items. | Counters, booking slots, stock/inventory decrement, balance transfers. |

---

### 5.1 Deep Dive: `WriteBatch`

#### When to Use:
- You already have all the IDs and values to write.
- You do not need to inspect the current database values before modifying them.
- You want to update multiple collections at once (e.g. create a review and trigger an increment on user stats).

#### Complete Implementation Pattern:
```dart
Future<void> submitDoctorReviewBatch({
  required String doctorId,
  required ReviewDto review,
}) async {
  try {
    final batch = _firestore.batch();

    // 1. Write the new review in its collection
    final reviewDocRef = _firestore.collection('reviews').doc();
    batch.set(reviewDocRef, review.toMap());

    // 2. Atomically update aggregate fields on the doctor document using FieldValue
    final doctorDocRef = _firestore.collection('users').doc(doctorId);
    batch.update(doctorDocRef, {
      'ratingCount': FieldValue.increment(1),
      'ratingTotal': FieldValue.increment(review.rating),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // 3. Commit atomically
    await batch.commit();
  } on FirebaseException catch (e) {
    throw e.toFirestoreAppException();
  } catch (e) {
    if (e is AppException) rethrow;
    throw UnexpectedException(message: e.toString());
  }
}
```

---

### 5.2 Deep Dive: `runTransaction`

#### When to Use:
- The write **strictly depends** on the current state of a document.
- Preventing **Race Conditions / Double-Booking**: e.g. two users trying to book the exact same slot at the exact same second, or spending money from a wallet balance.

#### Rules of Transactions:
1. **All Reads MUST occur before any Writes**: Never call `transaction.get()` after calling `transaction.set()` or `transaction.update()`.
2. **Must be idempotent**: The transaction callback may run multiple times if there is write contention. Keep UI or side-effects out of the callback.

#### Complete Implementation Pattern (Slot Booking / Financial Balance):
```dart
Future<void> bookAppointmentAtomic({
  required String slotId,
  required String patientId,
  required AppointmentDto appointment,
}) async {
  final slotRef = _firestore.collection('slots').doc(slotId);
  final appointmentRef = _firestore.collection('appointments').doc();

  try {
    await _firestore.runTransaction((transaction) async {
      // 1. ALL READS FIRST
      final slotSnapshot = await transaction.get(slotRef);

      if (!slotSnapshot.exists) {
        throw const NotFoundException(message: 'slot_not_found');
      }

      final isBooked = slotSnapshot.data()?['isBooked'] as bool? ?? false;
      if (isBooked) {
        // Business conflict detected: throw custom business exception
        throw const SlotAlreadyBookedException();
      }

      // 2. ALL WRITES AFTER READS
      transaction.update(slotRef, {
        'isBooked': true,
        'bookedBy': patientId,
        'bookedAt': FieldValue.serverTimestamp(),
      });

      transaction.set(appointmentRef, appointment.toMap());
    });
  } on SlotAlreadyBookedException {
    rethrow;
  } on FirebaseException catch (e) {
    throw e.toFirestoreAppException();
  } catch (e) {
    if (e is AppException) rethrow;
    throw UnexpectedException(message: e.toString());
  }
}
```

---

## 🔒 6. Firestore Security Rules: Principles & Production Templates

Security Rules are your server-side defense. Never rely solely on client-side Flutter logic.

### 6.1 Core Rules Principles
1. **Default Deny**: Deny all reads and writes by default.
2. **Helper Functions**: Write reusable functions for authentication, role checks, and ownership.
3. **Validate Schemas & Types**: Ensure required fields exist and have correct types.
4. **Never Trust Request Data for Author IDs**: Check that `request.resource.data.userId == request.auth.uid`.

### 6.2 Production Security Rules Template (`firestore.rules`)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // ==========================================
    // Helper Functions
    // ==========================================
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
    }
    
    function isAdmin() {
      return isAuthenticated() && getUserRole() == 'admin';
    }

    function isDoctor() {
      return isAuthenticated() && getUserRole() == 'doctor';
    }

    // ==========================================
    // Users Collection & Profile Data
    // ==========================================
    match /users/{userId} {
      // Anyone authenticated can read doctor profiles; users can read their own profile
      allow read: if isAuthenticated();
      
      // Only user can update their profile; Admins have full access
      allow update: if isOwner(userId) || isAdmin();
      allow create, delete: if isAdmin();
      
      // Subcollection: Private Notifications
      match /notifications/{notificationId} {
        allow read, write: if isOwner(userId);
      }
    }

    // ==========================================
    // Appointments (Atomic Booking Rules)
    // ==========================================
    match /appointments/{appointmentId} {
      // Users can only read appointments where they are the patient or doctor
      allow read: if isAuthenticated() && (
        resource.data.patientId == request.auth.uid || 
        resource.data.doctorId == request.auth.uid || 
        isAdmin()
      );
      
      // Patients can create an appointment if they set themselves as patientId
      allow create: if isAuthenticated() && 
        request.resource.data.patientId == request.auth.uid &&
        request.resource.data.status == 'pending';
        
      // Only the doctor or admin can change appointment status (accept/cancel)
      allow update: if isAuthenticated() && (
        resource.data.doctorId == request.auth.uid || isAdmin()
      );
    }

    // ==========================================
    // Master Config / Specialties (Read-only for clients)
    // ==========================================
    match /specialties/{specialtyId} {
      allow read: if isAuthenticated();
      allow write: if isAdmin();
    }
  }
}
```

---

## 📡 7. Streams, Pagination & Real-time Listeners

### 7.1 Robust Stream Handling
Always handle errors inside the stream pipeline to prevent unhandled stream crashes:
```dart
Stream<List<AppointmentEntity>> watchUserAppointments(String userId) {
  return _firestore
      .collection('appointments')
      .where('patientId', isEqualTo: userId)
      .orderBy('date', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.toEntity()).toList())
      .handleError((error) {
        if (error is FirebaseException) {
          throw error.toFirestoreAppException();
        }
        throw UnexpectedException(message: error.toString());
      });
}
```

### 7.2 Cursor-Based Pagination (`startAfterDocument`)
Never use client-side slicing or offset pagination (which incurs massive read costs in Firestore). Use cursor-based pagination:
```dart
Future<List<DoctorDto>> fetchDoctorsPaginated({
  DocumentSnapshot? lastDocument,
  int limit = 10,
}) async {
  try {
    Query query = _firestore
        .collection('users')
        .where('role', isEqualTo: 'doctor')
        .orderBy('ratingAverage', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final querySnapshot = await query.get();
    return querySnapshot.docs.map((doc) => DoctorDto.fromDoc(doc)).toList();
  } on FirebaseException catch (e) {
    throw e.toFirestoreAppException();
  }
}
```

---

## 🚀 8. Cross-Project Implementation Guide & Step-by-Step Blueprint

To apply this architecture to any new Flutter project from scratch, follow this exact sequence:

### Step 1: Core Setup
1. Copy or create `lib/core/constants/firebase_error_codes.dart` (copy Section 2.1).
2. Create the exception hierarchy in `lib/core/exceptions/app_exceptions.dart` (copy Section 2.2).
3. Implement `lib/core/exceptions/firebase_exception_mapper.dart` (copy Section 2.3).
4. Implement `Failure` classes in `lib/core/failure/failure.dart` and the `ExceptionMapper` extension.

### Step 2: Localization Extension (Presentation Layer Only)
Create `lib/core/extensions/failure_extension.dart`:
```dart
extension FailureLocalizationX on Failure {
  String toLocalizedMessage(BuildContext context) {
    // Return translation using your project's localization tool (slang, easy_localization, l10n)
    return switch (this) {
      InvalidCredentialsFailure() => context.tr.errors.invalidCredentials,
      EmailAlreadyInUseFailure() => context.tr.errors.emailAlreadyInUse,
      PermissionDeniedFailure() => context.tr.errors.permissionDenied,
      NetworkFailure() => context.tr.errors.noInternet,
      CancelledByUserFailure() => '', // Silent return
      _ => context.tr.errors.genericError,
    };
  }
}
```

### Step 3: Implement Services & Repositories
1. Wrap all Firestore calls with `on FirebaseException catch (e) { throw e.toFirestoreAppException(); }`.
2. Wrap all Auth calls with `on FirebaseAuthException catch (e) { throw e.toAuthAppException(); }`.
3. In Repositories: catch `AppException` and return `Left(e.toFailure())`.

---

## ✅ 9. Verification Checklist

Before considering any Firebase task complete in any project, verify this checklist:
- [ ] **No UI in Data/Domain**: Zero imports of localization or UI libraries in services/data sources/repositories.
- [ ] **Unified Catch Blocks**: All SDK calls caught using `.toAuthAppException()` or `.toFirestoreAppException()`.
- [ ] **Zero Data Leak**: No `e.toString()` or raw codes exposed to the user.
- [ ] **User Cancellation Handled**: Silent return with `AuthInitial()` or no-op on `CancelledByUserFailure`.
- [ ] **Atomic Writes Used Correctly**:
  - `WriteBatch` used when multiple documents are written without reading.
  - `runTransaction` used when writes depend on current reads (preventing race conditions).
- [ ] **Subcollections vs Root**: Collections structured intentionally based on querying requirements.
- [ ] **Security Rules Aligned**: Document schemas match rules validation.
- [ ] **No Memory Leaks**: Secondary Firebase Apps deleted via `delete()`.
- [ ] **Code Verification**: Passed `dart analyze` with 0 issues.
