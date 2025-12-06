# IPC Channel Documentation

This document lists all IPC channels in the LENA application, ensuring each channel has both an invoker (renderer) and handler (main).

## Type-Safe IPC System

All IPC channels are defined in `/src/shared/ipc/channels.ts` with their parameter and return types. This ensures compile-time type safety across the entire application.

## Channel Inventory

### Chat Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `chat:get-all` | - useIPC hook<br>- chatSlice (fetchChats) | chatHandlers.ts | ✅ Complete |
| `chat:get-by-id` | - useIPC hook | chatHandlers.ts | ✅ Complete |
| `chat:create` | - useIPC hook<br>- chatSlice (createChat) | chatHandlers.ts | ✅ Complete |
| `chat:update` | - useIPC hook | chatHandlers.ts | ✅ Complete |
| `chat:delete` | - useIPC hook<br>- chatSlice (deleteChat) | chatHandlers.ts | ✅ Complete |
| `chat:clear-all` | - useIPC hook | chatHandlers.ts | ✅ Complete |
| `chat:analyze` | - useIPC hook<br>- chatSlice (analyzeChat) | chatHandlers.ts | ✅ Complete |

### System Prompt Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `system-prompt:get-all` | useIPC hook (useSystemPrompts) | chatHandlers.ts | ✅ Complete |
| `system-prompt:create` | useIPC hook (useSystemPrompts) | chatHandlers.ts | ✅ Complete |
| `system-prompt:update` | useIPC hook (useSystemPrompts) | chatHandlers.ts | ✅ Complete |
| `system-prompt:delete` | useIPC hook (useSystemPrompts) | chatHandlers.ts | ✅ Complete |

### Task Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `task:create` | - useIPC hook<br>- tasksSlice (addTask) | taskHandlers.ts | ✅ Complete |
| `task:get-all` | - useIPC hook<br>- tasksSlice (fetchTasks) | taskHandlers.ts | ✅ Complete |
| `task:update` | - useIPC hook<br>- tasksSlice (updateTask) | taskHandlers.ts | ✅ Complete |

### Memory Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `memory:save` | - useIPC hook<br>- memorySlice (addMemory) | memoryHandlers.ts | ✅ Complete |
| `memory:get-by-id` | useIPC hook | memoryHandlers.ts | ✅ Complete |
| `memory:get-all` | - useIPC hook<br>- memorySlice (fetchMemories) | memoryHandlers.ts | ✅ Complete |
| `memory:delete` | - useIPC hook<br>- memorySlice (deleteMemory) | memoryHandlers.ts | ✅ Complete |

### Voice Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `voice:start-recording` | - useIPC hook<br>- useVoice hook | voiceHandlers.ts | ✅ Complete |
| `voice:stop-recording` | - useIPC hook<br>- useVoice hook | voiceHandlers.ts | ✅ Complete |
| `voice:send-message` | useIPC hook (useSendVoiceMessage) | voiceHandlers.ts | ✅ Complete |

### Config Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `config:get` | useIPC hook (useConfig) | configHandlers.ts | ✅ Complete |
| `config:save` | useIPC hook (useConfig) | configHandlers.ts | ✅ Complete |
| `config:get-ollama-models` | useIPC hook (useConfig) | configHandlers.ts | ✅ Complete |
| `config:select-local-model` | useIPC hook (useConfig) | configHandlers.ts | ✅ Complete |

### LLM Channels

| Channel Name | Invoker Location | Handler Location | Status |
|--------------|------------------|------------------|--------|
| `llm:initialize` | TBD - needs invoker | llmHandlers.ts | ⚠️ Handler only |
| `llm:chat-stream` | TBD - needs invoker | llmHandlers.ts | ⚠️ Handler only |
| `llm:abort` | TBD - needs invoker | llmHandlers.ts | ⚠️ Handler only |
| `llm:summarize` | useIPC hook (useSummarize) | llmHandlers.ts | ✅ Complete |

## Adding New Channels

When adding a new IPC channel:

1. **Define the channel** in `/src/shared/ipc/channels.ts` with its types:
   ```typescript
   export interface MyFeatureChannels {
     'my-feature:do-something': {
       params: [arg1: string, arg2: number];
       returns: { success: true; data: string } | { success: false; error: string };
     };
   }
   ```

2. **Add to IPCChannelMap**:
   ```typescript
   export interface IPCChannelMap extends
     ChatChannels,
     // ... other channels
     MyFeatureChannels {}
   ```

3. **Create the handler** in `/src/main/ipc/myFeatureHandlers.ts`:
   ```typescript
   import { ipcMain } from 'electron';
   import { createIpcHandler } from '../../shared/ipc/handler';
   
   function setupMyFeatureHandlers(dependencies) {
     const ipcHandle = createIpcHandler(ipcMain);
     
     ipcHandle('my-feature:do-something', async (event, arg1, arg2) => {
       try {
         // Implementation
         return { success: true as const, data: 'result' };
       } catch (error) {
         return { success: false as const, error: error.message };
       }
     });
   }
   
   export = setupMyFeatureHandlers;
   ```

4. **Create the invoker** in `/src/renderer/src/hooks/useMyFeature.ts`:
   ```typescript
   import { useIPC } from './useIPC';
   
   export function useMyFeature() {
     const [doSomething] = useIPC('my-feature:do-something');
     return { doSomething };
   }
   ```

5. **Update this documentation** with the new channel information.

## Naming Conventions

- Channel names use the format: `<feature>:<action>`
- Features: `chat`, `task`, `memory`, `voice`, `config`, `llm`, `system-prompt`
- Actions: `get-all`, `get-by-id`, `create`, `update`, `delete`, `save`, etc.
- Use kebab-case for multi-word names

## Type Safety Benefits

- ✅ Compile-time checking of channel names
- ✅ Parameter type validation
- ✅ Return type validation
- ✅ Auto-completion in IDEs
- ✅ Refactoring safety
- ✅ Documentation through types
