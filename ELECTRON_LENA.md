# LENA - Advanced Personal AI Assistant

> **Product Philosophy:** LENA is designed to be a **Personal AI Assistant** with deep capabilities—memory, context, long-term knowledge, and reasoning. It is **not** merely a task management system. This is a **production-grade application**, engineered with the highest standards for stability, maintainability, and observability. We prioritize correctness and long-term reliability over shortcuts.

---

## � Project Overview

LENA is a sophisticated, voice-activated AI assistant built for macOS. It leverages local Large Language Models (LLMs) to provide privacy-focused, context-aware assistance.

**Key Engineering Pillars:**
1.  **Production Mindset**: Every feature is built as if it were a paid commercial product. No "hacky" fixes.
2.  **Observability First**: Debugging, logging, and diagnostics are built-in requirements, not afterthoughts.
3.  **Local-First Privacy**: All intelligence runs locally or via controlled endpoints, ensuring user data sovereignty.
4.  **Scalable Architecture**: Strict separation of concerns between the Main (Backend) and Renderer (Frontend) processes.

---

## 🛠 Tech Stack

### Core Runtime
- **Electron**: Production-hardened desktop runtime.
- **React 18**: Component-based UI library.
- **Vite**: High-performance build tool and dev server.
- **TypeScript**: **Strict** typing is enforced for all new code.

### State & Data Persistence
- **Redux Toolkit**: Predictable global state management with strict unidirectional data flow.
- **PGlite (PostgreSQL WASM)**: Full-featured SQL database running locally.
- **Drizzle ORM**: Type-safe database queries and schema management.

### AI & Intelligence Engine
- **Ollama / Llama.cpp**: Local inference for LLMs.
- **Picovoice Porcupine**: High-accuracy wake word detection.
- **Vector Search**: (Planned) For semantic memory retrieval.

---

## 🏗 Architecture & Design Patterns

The project follows a strict **Main-Renderer** architecture with a secure bridge.

### 1. Main Process (Backend)
Located in `src/main/`. Acts as the trusted backend.
- **Managers**: Handle business logic (e.g., `DatabaseManager`, `VoiceManager`).
- **Repositories**: Direct database access layer (Drizzle).
- **Services**: Complex orchestration (e.g., `ConversationAnalysisService`).
- **IPC Handlers**: The *only* entry points for the Renderer.

### 2. Renderer Process (Frontend)
Located in `src/renderer/`. Acts as the presentation layer.
- **Redux Store**: The single source of truth for UI state.
- **Slices**: Feature-based state modules (`chatSlice`, `memorySlice`).
- **Components**: Pure functional components, co-located with their styles.

### 3. IPC Bridge (The "API")
Communication is strictly typed and handled via `electron.ipcRenderer.invoke`.
- **Pattern**: Request/Response (Async).
- **Security**: Context Isolation is enabled. Node integration is disabled in the renderer.

---

## 🔍 Production-Level Logging & Debugging

LENA implements **enterprise-grade observability** with structured logging and state visualization tools.

### 1. Structured Logging System

**Main Process (Backend)**:
- **Library**: `electron-log` with file rotation
- **Log Location**: `{userData}/logs/main.log` (rotates at 5MB)
- **Features**: 
  - Structured JSON context in every log
  - Specialized methods for IPC, DB, LLM, and service logging
  - Automatic environment detection (dev vs production)
  - Stack trace capture for errors

**Renderer Process (Frontend)**:
- **Library**: Custom lightweight logger
- **Output**: Browser console with timestamps and context
- **Features**:
  - Redux action logging middleware
  - Component lifecycle tracing
  - IPC invocation tracking

**Usage Example:**
```typescript
import { logger } from './utils/logger';

// Main process
logger.ipc('chat:get-all', { userId: 123 }, 42); // Handler, args, execution time
logger.db('SELECT * FROM messages', 15, 100); // Query, time, row count
logger.llm('summarize', { modelName: 'llama3', tokens: 150 });
logger.error('Database connection failed', { host: 'localhost' }, error);

// Renderer process
logger.info('User logged in', { userId: 123 });
logger.component('ChatPage', 'mounted', { chatId: 'abc123' });
logger.redux('chat/fetchChats/fulfilled', { count: 5 });
```

**Log Levels**: ERROR, WARN, INFO, DEBUG, TRACE

**❌ DO NOT use `console.log()` directly.** Use the structured logger.

### 2. Redux DevTools Integration

**Installation**: [Redux DevTools Extension](https://chrome.google.com/webstore/detail/redux-devtools/lmhkpmbekcpmknklioeibfkpmmfibljd)

**⚠️ IMPORTANT**: Redux DevTools is **THE** tool for debugging Redux state. Do NOT log Redux state manually with JSON.stringify or custom middleware - DevTools does this infinitely better.

**Enabled Features**:
- ⌚ **Time Travel Debugging**: Rewind/replay actions to reproduce bugs
- 📊 **State Inspector**: View full Redux state tree at any point in time (live object inspection, not JSON)
- 📝 **Action Tracer**: See action payloads and stack traces (25 frames deep)
- 💾 **State Export/Import**: Save state snapshots for bug reports
- 🎮 **Manual Dispatch**: Inject actions directly from DevTools
- 🔄 **Action Reordering**: Test different action sequences
- 📌 **State Persistence**: Persist state across page reloads (dev mode)

**Debugging Workflow**:
1. **Open DevTools**: Right-click → Inspect → Redux tab
2. **Reproduce Bug**: Watch actions appear in real-time
3. **Inspect State**: Click any action to see before/after state (live objects, not strings)
4. **Time Travel**: Use slider to jump to exact moment bug occurred
5. **Export State**: Save state snapshot for issue reporting

### 3. Database Inspection

**Drizzle Studio**: Run `npx drizzle-kit studio` to open a web-based database inspector.
- View/edit tables (`messages`, `memories`, `tasks`, `conversation_threads`)
- Execute raw SQL queries
- Inspect foreign key relationships
- Monitor query performance

### 4. IPC Communication Tracing

All IPC invocations are automatically logged with:
- Handler name
- Request arguments (truncated to 200 chars)
- Execution time in milliseconds
- Success/failure status

**Main Process Output:**
```
[2024-12-05 00:18:57.123] [DEBUG] [IPC] chat:get-all | {"handler":"chat:get-all","args":"{}","executionTimeMs":42}
```

**Renderer Process Output:**
```
[2024-12-05T00:18:57.123Z] [DEBUG] [IPC] Invoking chat:get-all | {"channel":"chat:get-all","args":"{}"}
```

### 5. Error Boundaries & Stack Traces

React Error Boundaries capture component crashes. All errors include:
- Full stack traces
- Component hierarchy
- Redux state snapshot (via DevTools)
- Logged to both console and main process logs

### 6. Recommended Debugging Workflow

**For UI Bugs:**
1. **Check Redux State**: DevTools → State tab → Verify data is present
2. **Trace Actions**: Look for `pending`/`fulfilled`/`rejected` actions
3. **Inspect Payloads**: Click action → Verify payload structure
4. **Time Travel**: Jump to action before bug → step forward to isolate

**For Backend Bugs:**
1. **Check Terminal Logs**: Look for IPC handler logs in `npm run dev` terminal
2. **Verify Database**: Run Drizzle Studio → Inspect table contents
3. **Check Main Logs**: Open `{userData}/logs/main.log` for full history
4. **Trace Execution**: Look for timing data (slow queries, long operations)

**For Integration Bugs (IPC):**
1. **Renderer**: Check IPC invocation logs (channel name, args)
2. **Main**: Check IPC handler logs (execution time, errors)
3. **Redux**: Verify async thunk transitions (pending → fulfilled)
4. **Database**: Confirm data was persisted correctly

### 7. Performance Monitoring

**Built-in Performance Tracking:**
- IPC handler execution time (logged automatically)
- Database query duration (logged via `logger.db()`)
- LLM inference latency (logged via `logger.llm()`)

**Future**: Planned integration with performance marks for detailed tracing.

### 8. Log File Locations

**macOS**: `~/Library/Application Support/lena-assistant/logs/main.log`  
**Windows**: `%APPDATA%\lena-assistant\logs\main.log`  
**Linux**: `~/.config/lena-assistant/logs/main.log`

**Programmatic Access:**
```typescript
import { logger } from './utils/logger';
console.log('Logs at:', logger.getLogPath());
```

---

**📘 For detailed logging documentation, see [docs/LOGGING_AND_DEVTOOLS.md](./docs/LOGGING_AND_DEVTOOLS.md)**

---

## 🛡 Best Practices & Coding Standards

### Engineering Standards
- **Correctness > Speed**: Do not merge code that "mostly works". It must handle edge cases (empty states, errors, loading).
- **Strict TypeScript**: No `any`. Define interfaces for all Props, State, and IPC payloads.
- **Structured Logging**: **NEVER use `console.log()` directly.** Use the structured logger (`import { logger } from './utils/logger'`). All logs must include context where applicable.
- **Comments**: Only explain if it's not immediately obvious. Explain *why*, not *what*. No redundant or auto-generated comments.

### State Management (Redux)
- **Thunks for Async**: All side effects (API calls, DB reads) MUST go through `createAsyncThunk`.
- **Selectors**: Use memoized selectors (`createSelector`) for derived data to prevent unnecessary re-renders.
- **Immutability**: Never mutate state outside of `createSlice` reducers.
- **DevTools**: Always test with Redux DevTools to verify action sequences and state transitions.

### UI/UX Philosophy
- **Premium Feel**: Animations should be smooth (60fps). Use CSS transitions for hover states.
- **Feedback**: Every user action needs feedback (loading spinners, toast notifications, optimistic updates).
- **Aesthetics**: Follow the "Glassmorphism" design system defined in `App.css`.

---

## 📂 Folder Structure

```
src/
├── main/                       # Backend (Node.js/Electron)
│   ├── db/                     # Drizzle Schema & Config
│   ├── ipc/                    # IPC Route Handlers
│   ├── managers/               # Domain Logic
│   └── services/               # AI & Complex Processing
│
├── renderer/                   # Frontend (React)
│   ├── src/
│   │   ├── components/         # UI Components (Feature-grouped)
│   │   ├── hooks/              # React Hooks
│   │   ├── store/              # Redux Store & Slices
│   │   └── App.tsx             # Root Component
│
└── drizzle/                    # SQL Migrations
```

---

## ⚠️ Areas for Improvement (Roadmap)

1.  **Full TypeScript Migration**: Complete the conversion of legacy `.js` files in `src/main` to `.ts`.
2.  **Logging Migration**: Complete migration of all remaining `console.*` calls to structured logging (see `docs/LOGGING_AND_DEVTOOLS.md`).
3.  **Unit Testing**: Add Jest/Vitest for critical business logic (Managers, Reducers).
4.  **Performance Tracing**: Implement performance marks to measure LLM inference latency.

---

## 🤝 Contribution & Developer Experience (DX)

We value a smooth developer experience.

1.  **Setup**:
    ```bash
    npm install
    npx drizzle-kit push:pglite  # Setup DB
    npm run dev                  # Start Main + Renderer
    ```
2.  **Linting**: Run `npm run lint` before committing.
3.  **Pull Requests**:
    - Describe the *problem* and the *solution*.
    - Include screenshots for UI changes.
    - Verify that no new console warnings were introduced.

---
*Maintained by the LENA Engineering Team*