# LENA - Advanced Personal AI Assistant (Flutter Edition)

> **Product Philosophy:** LENA is designed to be a **Personal AI Assistant** with deep capabilities—memory, context, long-term knowledge, and reasoning. It is **not** merely a task management system. This is a **production-grade application**, engineered with the highest standards for stability, maintainability, and observability. We prioritize correctness and long-term reliability over shortcuts.

---

## 🎯 Project Overview

LENA is a sophisticated, voice-activated AI assistant built for macOS (and other platforms). It leverages local Large Language Models (LLMs) to provide privacy-focused, context-aware assistance.

**Key Engineering Pillars:**
1.  **Production Mindset**: Every feature is built as if it were a paid commercial product. No "hacky" fixes.
2.  **Observability First**: Debugging, logging, and diagnostics are built-in requirements.
3.  **Local-First Privacy**: All intelligence runs locally or via controlled endpoints.
4.  **Scalable Architecture**: Strict Clean Architecture (Data, Domain, Presentation).

---

## 🛠 Tech Stack

### Core Runtime
-   **Flutter**: Production-hardened UI toolkit.
-   **Dart**: **Strict** typing is enforced (`strict-casts`, `strict-inference`, `no-dynamic`).
-   **GoRouter**: Declarative routing.

### State & Data Persistence
-   **Riverpod**: Predictable global state management with strict unidirectional data flow.
-   **Drift (SQLite)**: Type-safe, reactive, persistent SQL database.
-   **Shared Preferences**: For lightweight settings.

### AI & Intelligence Engine
-   **Ollama**: Local inference for LLMs (via HTTP).
-   **Porcupine Flutter**: High-accuracy wake word detection.
-   **LangChain Dart**: (Planned) For orchestration and vector search.

---

## 🏗 Architecture & Design Patterns

The project follows a strict **Clean Architecture** with separation of concerns.

### 1. Data Layer (`lib/data`)
Handles data retrieval and storage.
-   **Data Sources**: Remote APIs (Ollama) and Local DB (Drift).
-   **Models**: DTOs (Data Transfer Objects) with `freezed` and `json_serializable`.
-   **Repositories**: Implementation of domain interfaces.

### 2. Domain Layer (`lib/domain`)
Pure business logic. No Flutter dependencies (mostly).
-   **Entities**: Core business objects (Immutable).
-   **Repositories**: Abstract interfaces.
-   **Use Cases**: Specific business actions (e.g., `SendMessage`, `GetMemories`).

### 3. Presentation Layer (`lib/presentation`)
UI and State Management.
-   **Providers**: Riverpod providers managing state.
-   **Screens**: UI Pages.
-   **Widgets**: Reusable components (Glassmorphism).

---

## 🔍 Production-Level Logging & Debugging

LENA implements **enterprise-grade observability**.

### 1. Structured Logging System
-   **Library**: `logger` package with custom printers.
-   **Features**:
    -   Structured context in every log.
    -   No `print()` allowed (enforced by linter).
    -   Different levels: `debug`, `info`, `warning`, `error`, `wtf`.

**Usage Example:**
```dart
import 'package:flutter_lena/core/utils/logger.dart';

logger.i('User logged in', error: null, stackTrace: null);
logger.d('Fetching chats', {'userId': 123});
```

### 2. DevTools Integration
-   **Flutter DevTools**: For performance profiling and widget inspection.
-   **Riverpod Logger**: Custom `ProviderObserver` to log all state changes.

---

## 🛡 Best Practices & Coding Standards

### Engineering Standards
-   **Correctness > Speed**: Handle edge cases (empty states, errors, loading).
-   **Strict TypeScript (Dart)**: No `dynamic`. Define classes/records for all data.
-   **Structured Logging**: **NEVER use `print()` directly.**
-   **Comments**: Explain *why*, not *what*.

### State Management (Riverpod)
-   **AsyncNotifier**: For async state (API calls, DB reads).
-   **Immutability**: All state must be immutable (`freezed`).
-   **Providers**: Use `autoDispose` where possible to prevent memory leaks.

---

## 📂 Folder Structure

```
lib/
├── core/               # Core functionality (Theme, Router, Logger, Constants)
├── data/               # Data layer (Repositories, Data Sources, Models)
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/             # Domain layer (Entities, Use Cases, Repository Interfaces)
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/       # UI layer
    ├── providers/      # Riverpod providers
    ├── screens/        # Application screens
    └── widgets/        # Reusable UI components
```

---

## 🤝 Contribution

1.  **Setup**:
    ```bash
    flutter pub get
    flutter pub run build_runner build --delete-conflicting-outputs
    flutter run
    ```
2.  **Linting**: Run `flutter analyze` before committing.
