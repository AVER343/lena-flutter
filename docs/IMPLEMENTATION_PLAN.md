# 🚀 Implementation Plan: Business Logic & Components

This document outlines the specific business logic and UI components to be implemented in the Flutter application, based on the original Electron "LENA" application.

---

# 1. 🧠 Business Logic (Features & IPC Mapping)

The Electron app uses an IPC (Inter-Process Communication) architecture where the Renderer process invokes handlers in the Main process. In Flutter, this maps to the **Clean Architecture** layers:

-   **IPC Channel** → **Domain Repository Interface**
-   **Main Process Handler** → **Data Repository Implementation**
-   **Redux Slice / Hook** → **Riverpod Provider / Controller**

## 1.1 Feature: Chat (`lib/features/chat/`)

| IPC Channel (Electron) | Use Case / Repository Method (Flutter) | Description |
| :--- | :--- | :--- |
| `chat:create` | `createChat(ChatEntity)` | Create a new chat session. |
| `chat:get-all` | `getAllChats()` | Retrieve all chat sessions. |
| `chat:delete` | `deleteChat(String id)` | Delete a specific chat. |
| `chat:clear-all` | `clearAllChats()` | Delete all chat history. |
| `llm:chat` | `sendMessage(MessageEntity)` | Send a message to the LLM and get a response. |

## 1.2 Feature: Memory (`lib/features/memory/`)

| IPC Channel (Electron) | Use Case / Repository Method (Flutter) | Description |
| :--- | :--- | :--- |
| `memory:save` | `saveMemory(MemoryEntity)` | Save a new memory item. |
| `memory:get-all` | `getAllMemories()` | Retrieve all stored memories. |
| `memory:search` | `searchMemories(String query)` | Semantic/Text search over memories. |
| `memory:delete` | `deleteMemory(String id)` | Remove a memory item. |

## 1.3 Feature: Tasks (`lib/features/tasks/`)

| IPC Channel (Electron) | Use Case / Repository Method (Flutter) | Description |
| :--- | :--- | :--- |
| `task:create` | `createTask(TaskEntity)` | Create a new task. |
| `task:update` | `updateTask(TaskEntity)` | Update task status or details. |
| `task:delete` | `deleteTask(String id)` | Remove a task. |
| `task:get-all` | `getAllTasks()` | Retrieve all tasks. |

## 1.4 Feature: Voice (`lib/features/voice/`)

| IPC Channel (Electron) | Use Case / Repository Method (Flutter) | Description |
| :--- | :--- | :--- |
| `voice:get-config` | `getVoiceConfig()` | Get current voice settings (wake word, TTS). |
| `voice:set-config` | `setVoiceConfig(VoiceConfig)` | Update voice settings. |
| `voice:test-mic` | `testMicrophone()` | Start microphone test stream. |

## 1.5 Feature: Configuration (`lib/features/config/`)

| IPC Channel (Electron) | Use Case / Repository Method (Flutter) | Description |
| :--- | :--- | :--- |
| `config:get` | `getAppConfig()` | Get global app settings (theme, API keys). |
| `config:set` | `setAppConfig(AppConfig)` | Update global app settings. |

---

# 2. 🧩 UI Components (Widgets)

The Electron app centralized its UI components in `src/renderer/src/components/UI/`. These should be ported to `lib/core/widgets/` or feature-specific widget folders.

## 2.1 Core Reusable Widgets (`lib/core/widgets/`)

These components must use the **Design Tokens** defined in `lib/config/theme/`.

| Component | Electron File | Flutter Implementation Details |
| :--- | :--- | :--- |
| **AppButton** | `Button.tsx` | Variants: `primary`, `secondary`, `ghost`, `danger`. Sizes: `sm`, `md`, `lg`. |
| **AppInput** | `Input.tsx` | Text field with label, error text, and icon support. |
| **AppTextarea** | `Textarea.tsx` | Multi-line input with auto-resize capabilities. |
| **AppSelect** | `Select.tsx` | Dropdown menu with custom styling. |
| **AppCheckbox** | `Checkbox.tsx` | Custom styled checkbox with label. |
| **AppCard** | `Card.tsx` (implied) | Container with elevation, padding, and rounded corners. |
| **AppToggle** | `Toggle.tsx` (implied) | Switch for boolean settings. |
| **AppSlider** | `Slider.tsx` (implied) | Range slider for values (volume, sensitivity). |
| **AppModal** | `Modal.tsx` (implied) | Dialog wrapper with overlay and animations. |

## 2.2 Feature-Specific Components

### 💬 Chat Feature (`lib/features/chat/presentation/widgets/`)
-   **ChatInput**: Composition of `AppInput` and `AppButton` (send).
-   **MessageBubble**: Displays user/AI messages with markdown support.
-   **ChatList**: Scrollable list of messages.

### 🧠 Memory Feature (`lib/features/memory/presentation/widgets/`)
-   **MemoryList**: List view of memory items.
-   **MemoryItem**: Individual memory card.
-   **MemoryFilters**: Filter chips or dropdowns for memory types.

### ⚙️ Settings Feature (`lib/features/settings/presentation/widgets/`)
-   **SettingsSidebar**: Navigation for settings categories.
-   **SettingsSection**: Grouping container for related settings.
-   **VoiceSettingsPanel**:
    -   **PillControl**: Segmented control for options.
    -   **TestMicButton**: Gradient button with pulse animation.

---

# 3. 🗺️ Migration Map

This table maps the source Electron files to their destination in the Flutter project structure.

| Source (Electron) | Destination (Flutter) |
| :--- | :--- |
| `src/renderer/src/components/UI/` | `lib/core/widgets/` |
| `src/shared/ipc/channels.ts` | `lib/features/<feature>/domain/repositories/` |
| `src/main/ipc/<feature>Handlers.ts` | `lib/features/<feature>/data/repositories/` |
| `src/renderer/src/store/slices/` | `lib/features/<feature>/presentation/controllers/` |
| `src/renderer/src/pages/` | `lib/features/<feature>/presentation/screens/` |
| `src/shared/types/` | `lib/features/<feature>/domain/entities/` |

---

# 4. 📝 Implementation Priorities

1.  **Core Widgets**: Build the foundation (`AppButton`, `AppInput`, etc.) in `lib/core/widgets/`.
2.  **Chat Feature**: Implement the main chat loop (UI + Logic).
3.  **Settings UI**: Implement the settings screens, especially the **Voice Settings** redesign.
4.  **Memory Feature**: Implement memory storage and retrieval.
5.  **Tasks Feature**: Implement task management.

---

**Note**: Refer to `docs/ARCHITECTURE.md` for coding standards and rules when implementing these components.
