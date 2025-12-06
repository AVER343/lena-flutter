# Granular Path Aliases Reference

## Overview

We now have **granular path aliases** for common directories, making imports even cleaner and more semantic!

## Available Aliases

| Alias | Resolves To | Use For |
|-------|-------------|---------|
| `@/` | `/src/renderer/src/` | Any file in src (fallback) |
| `@shared/` | `/src/shared/` | Shared IPC types, utilities |
| `@components/` | `/src/renderer/src/components/` | All React components |
| `@hooks/` | `/src/renderer/src/hooks/` | Custom React hooks |
| `@store/` | `/src/renderer/src/store/` | Redux store configuration |
| `@slices/` | `/src/renderer/src/store/slices/` | Redux slices |
| `@types` | `/src/renderer/src/types/index.ts` | TypeScript types |
| `@ipc/` | `/src/renderer/src/ipc/` | IPC client |

## Usage Examples

### Before (Absolute with @/)
```typescript
import { Chat } from '@/types';
import { chatSlice } from '@/store/slices/chatSlice';
import ChatInput from '@/components/Chat/ChatInput';
import { useSettings } from '@/hooks/useSettings';
import { getIpcClient } from '@/ipc/IpcClient';
```

### After (Granular Aliases)
```typescript
import { Chat } from '@types';
import { chatSlice } from '@slices/chatSlice';
import ChatInput from '@components/Chat/ChatInput';
import { useSettings } from '@hooks/useSettings';
import { getIpcClient } from '@ipc/IpcClient';
```

## Common Patterns

### Importing Types
```typescript
// Clean and semantic
import { Chat, Message, Task, Memory } from '@types';
```

### Importing Redux Slices
```typescript
// Very clear what you're importing
import { fetchChats, createChat } from '@slices/chatSlice';
import { fetchTasks, addTask } from '@slices/tasksSlice';
import { fetchMemories } from '@slices/memorySlice';
```

### Importing Components
```typescript
// Organized by feature
import ChatInput from '@components/Chat/ChatInput';
import TaskList from '@components/Tasks/TaskList';
import Modal from '@components/Shared/Modal';
```

### Importing Hooks
```typescript
// All hooks in one place
import { useSettings } from '@hooks/useSettings';
import { useVoice } from '@hooks/useVoice';
import { useIpcClient } from '@hooks/useIPC';
```

### Importing IPC Client
```typescript
// Clear IPC-related imports
import { getIpcClient } from '@ipc/IpcClient';
```

### Importing Shared Code
```typescript
// Cross-process utilities
import { IPCChannelParams } from '@shared/ipc/channels';
import { createIpcHandler } from '@shared/ipc/handler';
```

## Real-World Example

### A Complete Component File
```typescript
// Types
import type { Chat, Message } from '@types';

// Redux
import { useAppDispatch, useAppSelector } from '@store/hooks';
import { fetchChats, createChat, deleteChat } from '@slices/chatSlice';

// Components
import ChatInput from '@components/Chat/ChatInput';
import MessageList from '@components/Chat/MessageList';
import Modal from '@components/Shared/Modal';

// Hooks
import { useSettings } from '@hooks/useSettings';

// IPC
import { getIpcClient } from '@ipc/IpcClient';

export function ChatPage() {
    const dispatch = useAppDispatch();
    const { chats } = useAppSelector(state => state.chat);
    // ...
}
```

## Benefits

### 1. **Semantic Clarity**
```typescript
// Immediately clear what you're importing
import { fetchChats } from '@slices/chatSlice';  // Redux slice
import ChatInput from '@components/Chat/ChatInput';  // Component
import { useVoice } from '@hooks/useVoice';  // Hook
```

### 2. **Shorter Imports**
```typescript
// Before
import { Chat } from '@/types';

// After
import { Chat } from '@types';  // Even shorter!
```

### 3. **Better Organization**
All imports of the same type are grouped by their alias, making it easier to see dependencies at a glance.

### 4. **Easier Refactoring**
If you move files within a category (e.g., reorganize components), the alias path stays the same.

## Choosing the Right Alias

| What You're Importing | Use This Alias |
|----------------------|----------------|
| Type definitions | `@types` |
| Redux slices | `@slices/` |
| Redux store config | `@store/` |
| React components | `@components/` |
| Custom hooks | `@hooks/` |
| IPC client | `@ipc/` |
| Shared IPC types | `@shared/` |
| Anything else | `@/` |

## Migration Guide

### Step 1: Identify Common Imports
Look for imports you use frequently across multiple files.

### Step 2: Use Specific Aliases
Replace generic `@/` imports with specific aliases:

```diff
- import { Chat } from '@/types';
+ import { Chat } from '@types';

- import { fetchChats } from '@/store/slices/chatSlice';
+ import { fetchChats } from '@slices/chatSlice';

- import ChatInput from '@/components/Chat/ChatInput';
+ import ChatInput from '@components/Chat/ChatInput';
```

### Step 3: Keep @/ for Edge Cases
Use `@/` for one-off imports or files that don't fit a category.

## Best Practices

1. **Be Consistent** - If you use `@slices/` in one file, use it everywhere
2. **Type Imports First** - Always import types at the top
3. **Group by Alias** - Organize imports by their alias type
4. **Use Specific Over Generic** - `@hooks/` is better than `@/hooks/`

## Example: Refactored Component

### Before
```typescript
import React from 'react';
import { useAppDispatch } from '@/store/hooks';
import { fetchTasks } from '@/store/slices/tasksSlice';
import TaskList from '@/components/Tasks/TaskList';
import { Task } from '@/types';
import { useSettings } from '@/hooks/useSettings';
```

### After
```typescript
import React from 'react';
import type { Task } from '@types';
import { useAppDispatch } from '@store/hooks';
import { fetchTasks } from '@slices/tasksSlice';
import TaskList from '@components/Tasks/TaskList';
import { useSettings } from '@hooks/useSettings';
```

**Benefits:**
- ✅ Types imported first with `type` keyword
- ✅ Each import uses the most specific alias
- ✅ Grouped by purpose (types, store, components, hooks)
- ✅ Shorter and more readable

## Configuration

### TypeScript (`tsconfig.json`)
```json
{
  "compilerOptions": {
    "paths": {
      "@/*": ["./src/*"],
      "@shared/*": ["../shared/*"],
      "@components/*": ["./src/components/*"],
      "@hooks/*": ["./src/hooks/*"],
      "@store/*": ["./src/store/*"],
      "@slices/*": ["./src/store/slices/*"],
      "@types": ["./src/types/index.ts"],
      "@ipc/*": ["./src/ipc/*"]
    }
  }
}
```

### Vite (`vite.config.ts`)
```typescript
{
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src'),
      '@shared': path.resolve(__dirname, '../shared'),
      '@components': path.resolve(__dirname, './src/components'),
      '@hooks': path.resolve(__dirname, './src/hooks'),
      '@store': path.resolve(__dirname, './src/store'),
      '@slices': path.resolve(__dirname, './src/store/slices'),
      '@types': path.resolve(__dirname, './src/types/index.ts'),
      '@ipc': path.resolve(__dirname, './src/ipc'),
    },
  },
}
```

## Troubleshooting

### Imports Not Resolving
1. Restart TypeScript server in VS Code
2. Restart Vite dev server
3. Check both `tsconfig.json` and `vite.config.ts` have matching aliases

### IntelliSense Not Working
1. Reload VS Code window
2. Check file is inside `src/renderer/src`
3. Verify alias spelling matches config

## Summary

You now have **8 path aliases** covering all common use cases:
- ✅ `@types` - Type definitions
- ✅ `@slices/` - Redux slices
- ✅ `@store/` - Redux store
- ✅ `@components/` - React components
- ✅ `@hooks/` - Custom hooks
- ✅ `@ipc/` - IPC client
- ✅ `@shared/` - Shared code
- ✅ `@/` - Fallback for everything else

Your imports are now more **semantic, shorter, and organized**! 🎉
