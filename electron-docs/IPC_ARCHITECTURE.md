```mermaid
graph TB
    subgraph "Shared Type Definitions"
        channels["/src/shared/ipc/channels.ts<br/>Type Definitions<br/>- ChatChannels<br/>- TaskChannels<br/>- MemoryChannels<br/>- VoiceChannels<br/>- ConfigChannels<br/>- LLMChannels<br/>- SystemPromptChannels"]
    end

    subgraph "Renderer Process"
        invoker["/src/shared/ipc/invoker.ts<br/>createIpcInvoker()"]
        useIPC["/src/renderer/src/hooks/useIPC.tsx<br/>Type-safe React hooks"]
        slices["Redux Slices<br/>- chatSlice<br/>- tasksSlice<br/>- memorySlice"]
        components["React Components"]
    end

    subgraph "Main Process"
        handler["/src/shared/ipc/handler.ts<br/>createIpcHandler()"]
        handlers["IPC Handlers<br/>- chatHandlers.ts<br/>- taskHandlers.ts<br/>- memoryHandlers.ts<br/>- voiceHandlers.ts<br/>- configHandlers.ts<br/>- llmHandlers.ts"]
        services["Services<br/>- DbManager<br/>- TaskManager<br/>- VoiceManager<br/>- AIManager"]
    end

    channels -->|TypeScript Types| invoker
    channels -->|TypeScript Types| handler
    
    invoker -->|Type-safe invoke| useIPC
    useIPC -->|Typed functions| slices
    useIPC -->|Typed functions| components
    
    handler -->|Register handlers| handlers
    handlers -->|Call services| services

    slices -.->|IPC call| handlers
    components -.->|IPC call| handlers

    style channels fill:#4CAF50,color:#fff
    style invoker fill:#2196F3,color:#fff
    style handler fill:#2196F3,color:#fff
```

## Type-Safe IPC Architecture

### Flow of a Type-Safe IPC Call

1. **Type Definition** (`/src/shared/ipc/channels.ts`)
   ```typescript
   'chat:create': {
     params: [chat: any];
     returns: { success: true; chat: any } | { success: false; error: string };
   }
   ```

2. **Renderer Invocation** (via `useIPC` hook)
   ```typescript
   const [createChat] = useIPC('chat:create');
   const result = await createChat(chatData); // TypeScript enforces types!
   ```

3. **Main Process Handler** (`chatHandlers.ts`)
   ```typescript
   ipcHandle('chat:create', async (event, chat) => {
     // TypeScript knows chat type from channel definition
     return { success: true as const, chat: result };
   });
   ```

### Channel Naming Convention

```
<feature>:<action>
   │        │
   │        └─ Action: what the channel does
   │           (get-all, create, update, delete, etc.)
   │
   └─ Feature: domain/module
      (chat, task, memory, voice, etc.)
```

### Examples

- ❌ Old: `get-chats`, `create-task`, `save-memory`
- ✅ New: `chat:get-all`, `task:create`, `memory:save`

### Safety Guarantees

| Guarantee | How It's Enforced |
|-----------|-------------------|
| **Channel exists** | TypeScript error if channel not in `IPCChannelMap` |
| **Correct params** | TypeScript validates parameter types against definition |
| **Correct return** | TypeScript validates return type matches definition |
| **Handler exists** | Runtime error if handler not registered |
| **Type consistency** | Shared types ensure both sides match |

### Adding a New Channel - Checklist

- [ ] Define channel in `/src/shared/ipc/channels.ts`
- [ ] Add to appropriate interface (`ChatChannels`, `TaskChannels`, etc.)
- [ ] Include in `IPCChannelMap`
- [ ] Create handler in `/src/main/ipc/<feature>Handlers.ts`
- [ ] Create invoker in renderer (hook or component)
- [ ] Update `/docs/IPC_CHANNELS.md`
- [ ] Test both directions

### Directory Structure

```
fiverr-lena/
├── src/
│   ├── shared/
│   │   └── ipc/                    # Type system core
│   │       ├── channels.ts         # ⭐ Type definitions
│   │       ├── invoker.ts          # Renderer helper
│   │       ├── handler.ts          # Main helper
│   │       └── index.ts            # Exports
│   │
│   ├── main/
│   │   └── ipc/                    # Handler implementations
│   │       ├── chatHandlers.ts     # ✅ Uses createIpcHandler()
│   │       ├── taskHandlers.ts     # ✅ Uses createIpcHandler()
│   │       ├── memoryHandlers.ts   # ✅ Uses createIpcHandler()
│   │       ├── voiceHandlers.ts    # ✅ Uses createIpcHandler()
│   │       ├── configHandlers.ts   # ✅ Uses createIpcHandler()
│   │       └── llmHandlers.ts      # ✅ Uses createIpcHandler()
│   │
│   └── renderer/
│       └── src/
│           ├── hooks/
│           │   └── useIPC.tsx      # ✅ Type-safe React hook
│           └── store/slices/
│               ├── chatSlice.ts    # ✅ Updated channels
│               ├── tasksSlice.ts   # ✅ Updated channels
│               └── memorySlice.ts  # ✅ Updated channels
│
└── docs/
    ├── IPC_CHANNELS.md             # Channel inventory
    ├── IPC_SYSTEM_IMPLEMENTATION.md # This summary
    └── IPC_ARCHITECTURE.md         # This diagram
```
