# IPC Channel & Clean Architecture Mapping

This document lists all original Electron IPC channels and explicitly maps them to the Flutter Clean Architecture structure.

**Legend:**
- **IPC Channel**: The command string used in Electron.
- **Repository Method**: The Dart method signature in the Domain layer (`Domain/Repositories`).
- **Use Case**: The specific application business logic class.

---

## 1. 💬 Chat Features

**Domain**: `lib/features/chat/`

| IPC Channel | Repository Method | Use Case Class | Status |
| :--- | :--- | :--- | :--- |
| `chat:get-all` | `Future<List<Chat>> getAllChats()` | `GetAllChatsUsecase` | ⏳ Pending |
| `chat:get-by-id` | `Future<Chat> getChatById(String id)` | `GetChatByIdUsecase` | ⏳ Pending |
| `chat:create` | `Future<Chat> createChat(Chat chat)` | `CreateChatUsecase` | ⏳ Pending |
| `chat:update` | `Future<void> updateChat(Chat chat)` | `UpdateChatUsecase` | ⏳ Pending |
| `chat:delete` | `Future<void> deleteChat(String id)` | `DeleteChatUsecase` | ⏳ Pending |
| `chat:clear-all` | `Future<void> clearAllChats()` | `ClearAllChatsUsecase` | ⏳ Pending |
| `llm:chat` | `Future<Message> sendMessage(Message msg)` | `SendMessageUsecase` | ⏳ Pending |

---

## 2. 🧠 Memory Features

**Domain**: `lib/features/memory/`

| IPC Channel | Repository Method | Use Case Class | Status |
| :--- | :--- | :--- | :--- |
| `memory:save` | `Future<void> saveMemory(Memory memory)` | `SaveMemoryUsecase` | ⏳ Pending |
| `memory:get-all` | `Future<List<Memory>> getAllMemories()` | `GetAllMemoriesUsecase` | ⏳ Pending |
| `memory:search` | `Future<List<Memory>> searchMemories(String query)` | `SearchMemoriesUsecase` | ⏳ Pending |
| `memory:delete` | `Future<void> deleteMemory(String id)` | `DeleteMemoryUsecase` | ⏳ Pending |

---

## 3. ✅ Task Features

**Domain**: `lib/features/tasks/`

| IPC Channel | Repository Method | Use Case Class | Status |
| :--- | :--- | :--- | :--- |
| `task:create` | `Future<Task> createTask(Task task)` | `CreateTaskUsecase` | ⏳ Pending |
| `task:get-all` | `Future<List<Task>> getAllTasks()` | `GetAllTasksUsecase` | ⏳ Pending |
| `task:update` | `Future<void> updateTask(Task task)` | `UpdateTaskUsecase` | ⏳ Pending |
| `task:delete` | `Future<void> deleteTask(String id)` | `DeleteTaskUsecase` | ⏳ Pending |

---

## 4. 🎙️ Voice Features

**Domain**: `lib/features/voice/`

| IPC Channel | Repository Method | Use Case Class | Status |
| :--- | :--- | :--- | :--- |
| `voice:start-recording` | `Stream<List<int>> startRecording()` | `StartRecordingUsecase` | ⏳ Pending |
| `voice:stop-recording` | `Future<String> stopRecording()` | `StopRecordingUsecase` | ⏳ Pending |
| `voice:set-config` | `Future<void> setVoiceConfig(VoiceConfig cfg)` | `SetVoiceConfigUsecase` | ⏳ Pending |

---

## 5. ⚙️ Configuration

**Domain**: `lib/features/config/`

| IPC Channel | Repository Method | Use Case Class | Status |
| :--- | :--- | :--- | :--- |
| `config:get` | `Future<AppConfig> getAppConfig()` | `GetAppConfigUsecase` | ⏳ Pending |
| `config:save` | `Future<void> saveAppConfig(AppConfig cfg)` | `SaveAppConfigUsecase` | ⏳ Pending |
| `config:get-ollama` | `Future<List<Model>> getLocalModels()` | `GetLocalModelsUsecase` | ⏳ Pending |

---

## 🛠️ Implementation Strategy

1.  **Define Entities**: Create pure Dart classes for `Chat`, `Message`, `Memory`, `Task` in their respective `domain/entities/` folders.
2.  **Create Repository Interfaces**: Define the abstract classes based on the "Repository Method" column above.
3.  **Implement Use Cases**: Create simple callable classes for each Use Case.
4.  **Implement Data Layer**: Create classes like `ChatRepositoryImpl` that implement the interfaces and talk to the local SQLite database or simple JSON storage initially.
