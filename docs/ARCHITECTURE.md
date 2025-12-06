# 1. 🎯 Project Philosophy

This project follows an enterprise-grade, scalable, strict Clean Architecture with Riverpod for state management.

## Objectives:

- **Zero ambiguity** in folder structure
- **Strong modularity**
- **Predictable data flow**
- **Testability**
- **Reproducible builds**
- **Minimal technical debt**
- **Avoiding clutter & inconsistent style**
- **Every file has a defined place, purpose, and naming rule**

## When in conflict:

**Always choose stricter, more explicit, more typed, more documented rules.**

---

# 2. 🗂️ Folder Structure (Absolute Root-Level Standard)

```
lib/
 ├── config/
 │    ├── env/                 # Environment configs (dev/staging/prod)
 │    ├── theme/               # Colors, spacing, typography, shapes, dark/light modes
 │    ├── router/              # GoRouter setup & route definitions
 │    ├── localization/        # i18n, translations
 │    └── constants/           # App-wide static constants
 │
 ├── core/
 │    ├── errors/              # AppExceptions, Failures
 │    ├── utils/               # Helpers, extensions, formatters
 │    ├── mixins/              # Shared mixins
 │    ├── services/            # Analytics, crashlytics, device info, secure storage wrappers
 │    ├── network/             # API client, interceptors, dio configs
 │    ├── storage/             # Hive/SharedPref wrappers
 │    └── widgets/             # Reusable UI components (buttons, cards, spacing widgets)
 │
 ├── features/
 │    ├── feature_name/
 │    │    ├── data/
 │    │    │    ├── models/        # DTOs, entities
 │    │    │    ├── datasources/   # API, local storage calls
 │    │    │    └── repositories/  # Repo implementation
 │    │    ├── domain/
 │    │    │    ├── entities/
 │    │    │    ├── usecases/
 │    │    │    └── repository/
 │    │    └── presentation/
 │    │         ├── screens/
 │    │         ├── controllers/   # Riverpod providers/notifiers
 │    │         └── widgets/
 │
 └── shared/
      ├── styles/           # Shorthand tokens for spacing & colors
      ├── hooks/            # Riverpod + Flutter hooks
      ├── extensions/       # Date, string, list, etc
      ├── animations/       # Common animation builders
      └── layouts/          # Responsive layouts, breakpoints
```

## Rules:

1.  **No folder shall contain files from another layer.**
2.  **No feature shall import another feature.**
3.  **Reusable and generic → `shared/`**
4.  **Truly global → `config/` or `core/`**

---

# 3. 🎨 Styling System (Design Tokens)

## 3.1 Color Tokens

Define semantic colors, not raw hex.

- `primary`
- `primaryContainer`
- `onPrimary`
- `secondary`
- `background`
- `surface`
- `error`
- `onSurface`
- `onBackground`
- `shadow`
- `outline`

**Rule:** Never use hex inside widgets. Only via theme tokens.

## 3.2 Spacing Scale (Strict)

Spacing tokens:

```dart
spaceXxs = 4
spaceXs  = 8
spaceSm  = 12
spaceMd  = 16
spaceLg  = 24
spaceXl  = 32
space2xl = 48
space3xl = 64
```

**Rules:**

- Never use raw numbers like `EdgeInsets.all(12)`.
- Always use spacing tokens: `EdgeInsets.all(Spacing.md)`

## 3.3 Typography Scale

- `displayLarge`, `displayMedium`, `displaySmall`
- `headlineLarge`, `headlineMedium`, `headlineSmall`
- `titleLarge`, `titleMedium`, `titleSmall`
- `bodyLarge`, `bodyMedium`, `bodySmall`
- `labelLarge`, `labelMedium`, `labelSmall`

**Rules:**

- No fixed font sizes in widgets.
- Use `Theme.of(context).textTheme.bodyMedium`.

## 3.4 Shape Tokens

Border radius:

```dart
radiusSm = 6
radiusMd = 10
radiusLg = 16
radiusXl = 24
```

---

# 4. 🧩 Component Guidelines

Reusable widgets live in: `core/widgets/`

Examples:

- `AppButton()`
- `AppTextField()`
- `AppCard()`
- `AppIconButton()`
- `AppLoadingIndicator()`
- `AppSpacing()`
- `AppDivider()`

**Rules:**

- No direct Material widget usage in screens unless wrapped.
- Use only approved tokens & theme.

---

# 5. ⚙️ Architecture Rules (Clean + Riverpod)

## 5.1 Riverpod Usage

**Providers**

Providers live per feature in:
`features/feature/presentation/controllers/`

**Provider Types**

- `StateNotifierProvider` → for logic-heavy states
- `FutureProvider` → single async fetch
- `StreamProvider` → real time updates

**Rules:**

- UI should never contain business logic.
- Providers never import widgets.
- Providers return immutable state.

## 5.2 Entities, DTOs, Usecases

- **Domain layer** only contains pure Dart classes.
- **Data layer** handles conversions: `fromJson`, `toJson`, mapping.
- **Usecases** are single-purpose classes.

Example:

```dart
class GetUserUsecase {
  final UserRepository repository;
  Future<User> call() => repository.getUser();
}
```

---

# 6. 🧪 Testing Standards

## Levels:

1.  **Unit Tests**
    - Models
    - Usecases
    - Repositories
2.  **Widget Tests**
    - Screens
    - Critical components
    - Golden tests for core components
3.  **Integration Tests**
    - Navigation
    - API flow

**Rules:**

- No test file without a meaningful assertion.
- One golden baseline per component.

---

# 7. 🧱 Constants & Imports

## 7.1 Constants Rules

- No magic strings in UI or logic.
- All constants live in: `config/constants/`

Example:

```dart
class AppStrings {
  static const timeoutError = "Request timed out";
}
```

## 7.2 Import Rules

- **Never** use relative imports going up folders (`../..`).
- **Use absolute imports** from `lib/`.

**Correct:**
```dart
import 'package:app/features/auth/presentation/screens/login.dart';
```

**Incorrect:**
```dart
import '../../screens/login.dart';
```

---

# 8. 📏 Naming Conventions

- **Files**: `snake_case.dart`
    - Example: `project_list_screen.dart`
- **Classes**: `PascalCase`
- **Variables**: `camelCase`
- **Providers**: `camelCase` + `Provider`
    - e.g., `userListProvider`
- **State classes**: `PascalCase` + `State`
- **Usecases**: `Verb` + `Noun` + `Usecase`
    - `GetUserUsecase`

---

# 9. 🧲 Hooks & Extensions

Store in:
- `shared/hooks/`
- `shared/extensions/`

Examples:
- `.isNullOrEmpty`
- `.capitalize`
- `.safeNavigate`
- `.milliseconds` (Duration helpers)

**Rules:**
- Extensions must be pure & side-effect free.
- Hooks cannot perform heavy async work without cancellation logic.

---

# 10. 🧭 Navigation Rules (GoRouter)

- All routes defined in `config/router/app_router.dart`
- Never create inline navigators inside screens.
- Only navigate using:
    - `context.go('/home')`
    - `context.push('/details')`
- Deep links must work automatically with route definitions.

---

# 11. 📦 Dependency Injection

- Use **Riverpod DI** — no `get_it`.
- Providers act as DI containers.
- API clients, repositories, services exposed through Providers.

Example:

```dart
final dioProvider = Provider((ref) => Dio());
final userRepositoryProvider =
    Provider((ref) => UserRepositoryImpl(ref.read(dioProvider)));
```

---

# 12. 🚀 Performance Rules

- Always use `const` where possible.
- Avoid rebuilding large widgets; use selective providers.
- Use `AutomaticKeepAlive` for tab-like screens.
- Paginate API calls.
- Use memoization for heavy computations.

---

# 13. 🔒 Security Standards

- API keys never stored in code.
- Use `.env` files processed at build time.
- `SecureStorage` for tokens.
- Hash sensitive data before caching.
- Do not expose stack traces in production.

---

# 14. 🧬 Environment Structure

- `config/env/dev.json`
- `config/env/prod.json`
- `config/env/staging.json`

Contains:
- `baseUrl`
- `analytics toggles`
- `feature flags`
- `caching rules`

---

# 15. 📄 File-Level Structure Rules

Each file must follow:

1.  Imports
2.  Constants (if local)
3.  Class definition
4.  Private methods
5.  Public API

Imports sorted by:
1.  Dart
2.  Flutter
3.  Packages
4.  Project imports (alphabetical)

---

# 16. 📚 Future Documentation Split

This master doc eventually becomes:

- `ARCHITECTURE.md`
- `STYLING.md`
- `SPACING.md`
- `TYPOGRAPHY.md`
- `COMPONENTS.md`
- `CODING_STANDARDS.md`
- `NAMING_CONVENTIONS.md`
- `IMPORT_RULES.md`
- `PROJECT_STRUCTURE.md`
- `RIVERPOD_GUIDE.md`
- `TESTING_GUIDELINES.md`
- `NAVIGATION_GUIDE.md`
- `SECURITY.md`
- `ENVIRONMENT_SETUP.md`

Each inherits rules from the master doc.
**In case of conflicts → master doc is authoritative.**
