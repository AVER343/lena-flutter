# IPC Quick Reference Card

## Using IPC in Your Code

### In React Components/Hooks (Renderer)

```typescript
import { useIPC } from '../hooks/useIPC';

function MyComponent() {
  // Option 1: Direct channel access
  const [getChats] = useIPC('chat:get-all');
  
  // Option 2: Pre-built hook (recommended)
  import { useChatManagement } from '../hooks/useIPC';
  const { getChats, createChat, deleteChat } = useChatManagement();
  
  // Call it
  const chats = await getChats();
}
```

### In Redux Slices (Renderer)

```typescript
const invoke = async (channel: string, ...args: any[]) => {
  const { ipcRenderer } = window.require('electron');
  return ipcRenderer.invoke(channel, ...args);
};

export const fetchChats = createAsyncThunk('chat/fetchChats', async () => {
  const chats = await invoke('chat:get-all');
  return chats;
});
```

### Creating Handlers (Main Process)

```typescript
import { ipcMain } from 'electron';
import { createIpcHandler } from '../../shared/ipc/handler';

function setupMyHandlers(dependencies) {
  const ipcHandle = createIpcHandler(ipcMain);
  
  ipcHandle('my-feature:do-something', async (event, arg1, arg2) => {
    try {
      const result = await dependencies.doSomething(arg1, arg2);
      return { success: true as const, data: result };
    } catch (error) {
      return { success: false as const, error: error.message };
    }
  });
}

export = setupMyHandlers;
```

## Available Hooks

| Hook | Channels |
|------|----------|
| `useChatManagement()` | chat:* |
| `useTaskManagement()` | task:* |
| `useMemoryManagement()` | memory:* |
| `useConfig()` | config:* |
| `useSystemPrompts()` | system-prompt:* |
| `useSendVoiceMessage()` | voice:send-message |
| `useSummarize()` | llm:summarize |
| `useIPC(channel)` | Any channel (generic) |

## All Channels At a Glance

### Chat
```typescript
'chat:get-all'       // () => Chat[]
'chat:get-by-id'     // (id: string) => Chat | null
'chat:create'        // (chat: any) => { success, chat } | { success, error }
'chat:update'        // (id: string, updates: any) => { success } | { success, error }
'chat:delete'        // (id: string) => { success } | { success, error }
'chat:clear-all'     // () => { success } | { success, error }
'chat:analyze'       // (id: string) => { success, result } | { success, error }
```

### Tasks
```typescript
'task:create'        // (task: any) => { success, task } | { success, error }
'task:get-all'       // () => { success, tasks } | { success, error }
'task:update'        // (id: string, updates: any) => { success } | { success, error }
```

### Memory
```typescript
'memory:save'        // (memory: any) => { success } | { success, error }
'memory:get-by-id'   // (id: string) => { success, memory } | { success, error }
'memory:get-all'     // () => { success, memories } | { success, error }
'memory:delete'      // (id: string) => { success } | { success, error }
```

### Voice
```typescript
'voice:start-recording'  // () => void
'voice:stop-recording'   // () => { transcript: string, response: string }
'voice:send-message'     // (message: string) => { success, response } | { success, error }
```

### Config
```typescript
'config:get'                // () => ConfigObject
'config:save'               // (config: Partial<Config>) => { success } | { success, error }
'config:get-ollama-models'  // (url: string) => { success, models } | { success, error }
'config:select-local-model' // () => string | null
```

### System Prompts
```typescript
'system-prompt:get-all'     // () => SystemPrompt[]
'system-prompt:create'      // (prompt: any) => { success, prompt } | { success, error }
'system-prompt:update'      // (prompt: any) => { success, prompt } | { success, error }
'system-prompt:delete'      // (id: string) => { success } | { success, error }
```

### LLM
```typescript
'llm:initialize'     // (modelPath: string, options?: any) => { success } | { success, error }
'llm:chat-stream'    // (prompt: string) => { success, response } | { success, error }
'llm:abort'          // () => { success } | { success, error }
'llm:summarize'      // (content: string) => { success, response } | { success, error }
```

## Common Patterns

### Success/Error Response
```typescript
// Handler returns:
return { success: true as const, data: result };
// OR
return { success: false as const, error: error.message };

// Caller checks:
const response = await invoke('my:channel', args);
if (!response.success) {
  console.error(response.error);
  return;
}
// Use response.data
```

### Type Assertions
Always use `as const` for literal types:
```typescript
return { success: true as const };  // ✅ Type is { success: true }
return { success: true };           // ❌ Type is { success: boolean }
```

### No Response Needed
```typescript
// Just return void if no response:
ipcHandle('voice:start-recording', async () => {
  await startRecording();
  // No return needed
});
```

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| Type error on channel name | Channel not in `IPCChannelMap` | Add it to `/src/shared/ipc/channels.ts` |
| Type error on params | Wrong parameter type | Check channel definition |
| Runtime error: No handler | Handler not registered | Ensure handler is set up and called from main |
| `success: boolean` error | Missing `as const` | Add `as const` to return values |

## Files to Know

- **Type Definitions**: `/src/shared/ipc/channels.ts`
- **React Hooks**: `/src/renderer/src/hooks/useIPC.tsx`
- **Handlers**: `/src/main/ipc/*.ts`
- **Documentation**: `/docs/IPC_CHANNELS.md`
