# Product Requirements Document: My Task Manager

**Course:** DES3113 — Mobile Application Development
**Type:** Lab Test Deliverable
**Platform:** Flutter (Android/iOS), Firebase Authentication, Cloud Firestore

---

## 1. Overview

My Task Manager is a single-user-scoped task management mobile app. Each user registers and logs in via Firebase Authentication, then manages a private list of tasks stored in Cloud Firestore. The app demonstrates end-to-end Create, Read, Update, Delete (CRUD) operations tied to an authenticated identity, with strict data isolation between users.

**Core principle:** A user can only ever see and modify their own tasks — never another user's.

---

## 2. Goals & Learning Outcomes

| Goal | Outcome Demonstrated |
|---|---|
| Connect Flutter to Firebase | Firebase project setup, `google-services.json` / `GoogleService-Info.plist` integration |
| Authenticate users | Firebase Authentication (email/password) — register, login, logout |
| Persist structured data | Cloud Firestore read/write, scoped per user |
| Implement CRUD | Add, view, edit, delete tasks |
| Version control & submission | Public GitHub repo with clean commit history |

---

## 3. User Roles

There is a single role in this app: **Authenticated User**. No admin, no shared/public data. Every Firestore query and write must be filtered/scoped to `request.auth.uid`.

---

## 4. Functional Requirements

### 4.1 Authentication (Firebase Auth)

| ID | Requirement |
|---|---|
| AUTH-1 | User can register with email + password |
| AUTH-2 | User can log in with email + password |
| AUTH-3 | User can log out |
| AUTH-4 | Empty email/password fields are validated client-side before submission |
| AUTH-5 | Auth errors (wrong password, email already in use, weak password) are surfaced to the user as readable messages |
| AUTH-6 | App should auto-route to Task List if a session already exists on launch (`authStateChanges` listener) |

### 4.2 Task CRUD (Cloud Firestore)

| ID | Requirement |
|---|---|
| CRUD-1 | **Create** — user can add a new task with title + description |
| CRUD-2 | **Read** — user sees a list of only their own tasks, ordered by `createdAt` (recommend descending, newest first) |
| CRUD-3 | **Update** — user can edit an existing task's title/description |
| CRUD-4 | **Delete** — user can delete a task, with a confirmation step to prevent accidental loss |
| CRUD-5 | All writes auto-attach `createdAt` (server timestamp) and the owning `userId` |

### 4.3 Screens

| Screen | Purpose |
|---|---|
| Login Screen | Email/password sign-in, link to Register |
| Register Screen | Email/password sign-up, link back to Login |
| Task List Screen | Displays current user's tasks; entry point to Add/Edit/Delete; logout action |
| Add Task Screen | Form to create a new task |
| Edit Task Screen | Form pre-filled with existing task data for editing |

### 4.4 App Flow

```
Start App
  └─ Check auth state
       ├─ Not logged in → Login Screen ⇄ Register Screen
       └─ Logged in → Task List Screen
                         ├─ Add Task Screen → (save) → back to Task List
                         ├─ Edit Task Screen → (save) → back to Task List
                         ├─ Delete Task (inline action + confirm) → back to Task List
                         └─ Logout → Login Screen
```

---

## 5. Data Model

### 5.1 Firestore Structure

Recommended structure — subcollection per user keeps security rules simple and queries naturally scoped:

```
/users/{userId}/tasks/{taskId}
```

Alternative (flatter) structure, if a single top-level collection is preferred for simplicity:

```
/tasks/{taskId}
  userId: string   ← required for query filtering & security rules
```

### 5.2 Task Document Schema

| Field | Type | Required | Notes |
|---|---|---|---|
| `title` | string | Yes | Task title entered by user |
| `description` | string | No (recommend required for UX completeness) | Short task description |
| `createdAt` | timestamp | Yes | Set via `FieldValue.serverTimestamp()` on creation |
| `userId` | string | Yes (if using flat structure) | Owner's Firebase Auth UID |

### 5.3 Firestore Security Rules (Critical — graded implicitly via correct data isolation)

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/tasks/{taskId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

If using the flat `/tasks/{taskId}` structure instead:

```js
match /tasks/{taskId} {
  allow read, update, delete: if request.auth != null && request.auth.uid == resource.data.userId;
  allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
}
```

> Without correct rules, any authenticated user could read/write any task — this directly violates the assignment's core requirement that "each user must only be able to view and manage their own tasks."

---

## 6. Technical Architecture

### 6.1 Suggested Stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart) |
| Auth | `firebase_auth` package |
| Database | `cloud_firestore` package |
| Firebase init | `firebase_core` + `flutterfire configure` |
| State management | `Provider` or `setState` (simple scope justifies a lightweight approach; avoid over-engineering for a lab test) |
| Navigation | Named routes or `Navigator.push` — no need for `go_router` complexity unless preferred |

### 6.2 Suggested Folder Structure

```
lib/
├── main.dart
├── models/
│   └── task.dart
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── task_list_screen.dart
│   ├── add_task_screen.dart
│   └── edit_task_screen.dart
├── services/
│   ├── auth_service.dart
│   └── firestore_service.dart
└── widgets/
    └── task_tile.dart
```

### 6.3 Key Implementation Notes

- **Stream-based list:** Use `StreamBuilder` on a Firestore query (`.where('userId', isEqualTo: uid)` or the subcollection path) so the Task List updates live without manual refresh.
- **Server timestamps:** Always use `FieldValue.serverTimestamp()` for `createdAt`, not client device time, to avoid clock-skew bugs.
- **Auth guard:** Wrap the root widget in an `authStateChanges` listener (e.g., `StreamBuilder<User?>`) to route between Auth screens and Task List automatically.
- **Form validation:** Use `TextFormField` + `Form` + `GlobalKey<FormState>` for empty-field validation rather than manual string checks.

---

## 7. Non-Functional Requirements

| Category | Requirement |
|---|---|
| Usability | UI should be simple but intentional — rubric explicitly rewards "more creative UI" (5 marks for code organization/UI) |
| Data integrity | Tasks must never leak across users, even with concurrent sessions |
| Error handling | Auth and Firestore errors should not crash the app; show snackbars/dialogs instead |
| Code organization | Clear separation of screens, services, and models (graded directly) |

---

## 8. Submission Requirements

Per the assignment, submit via MYGuru as a Word file containing:

- Name
- Matric Number
- GitHub Repository Link
- Screenshots of the working app (Login, Register, Task List, Add, Edit at minimum)

---

## 9. Marking Rubric Alignment

| Criteria | Marks | PRD Section Covering It |
|---|---|---|
| Firebase project setup and Flutter connection | 10 | §6.1, §6.3 |
| User registration using Firebase Authentication | 10 | §4.1 (AUTH-1) |
| User login and logout | 15 | §4.1 (AUTH-2, AUTH-3) |
| Add task function | 15 | §4.2 (CRUD-1), §4.3 Add Task Screen |
| Display task list from Firestore | 15 | §4.2 (CRUD-2), §6.3 stream-based list |
| Edit/update task function | 15 | §4.2 (CRUD-3), §4.3 Edit Task Screen |
| Delete task function | 10 | §4.2 (CRUD-4) |
| Code organization and simple UI | 5 | §6.2, §7 |
| Setup on GitHub | 5 | §8 |
| **Total** | **100** | |

---

## 10. Suggested Build Order (Phased)

1. **Phase 1 — Firebase Setup:** Create Firebase project, add Android/iOS app, run `flutterfire configure`, verify connection with a test print/log.
2. **Phase 2 — Auth Flow:** Build Login + Register screens, wire up `firebase_auth`, add the auth-state router in `main.dart`.
3. **Phase 3 — Firestore CRUD:** Build Task model, Firestore service (add/read/update/delete), wire Task List with `StreamBuilder`.
4. **Phase 4 — Add/Edit Screens:** Build forms, connect to service layer, validate inputs.
5. **Phase 5 — Delete + Confirmation:** Add delete action with confirm dialog.
6. **Phase 6 — Security Rules + Polish:** Lock down Firestore rules, refine UI, test with two separate accounts to confirm data isolation.
7. **Phase 7 — GitHub + Submission:** Push to a public repo, capture screenshots, compile the Word submission.

---

## 11. Open Risks / Decision Flags

- **Data structure choice** (subcollection vs. flat collection with `userId` field) should be locked in early — switching later means rewriting both queries and security rules.
- **Description field optionality:** the assignment schema doesn't mark `description` as strictly required; recommend requiring it for UX completeness, but flag if the grader expects it optional.
- **UI creativity vs. time budget:** only 5 marks are tied to UI polish — don't over-invest there at the expense of core CRUD/auth correctness, which carries 65+ marks.
