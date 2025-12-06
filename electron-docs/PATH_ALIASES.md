# Path Aliases Configuration

## Overview

We use TypeScript path aliases to avoid messy relative imports like `../../../something`. Instead, we use clean, absolute-style imports.

## Configured Aliases

| Alias | Resolves To | Usage |
|-------|-------------|-------|
| `@/*` | `/src/renderer/src/*` | All renderer source code |
| `@shared/*` | `/src/shared/*` | Shared code between main and renderer |

## Configuration Files

### TypeScript (`tsconfig.json`)
```json
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"],
      "@shared/*": ["../shared/*"]
    }
  }
}
```

### Vite (`vite.config.js`)
```javascript
{
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src'),
      '@shared': path.resolve(__dirname, '../shared'),
    },
  },
}
```

## Usage Examples

### Before (Messy Relative Imports)
```typescript
// ❌ Hard to read and maintain
import { Chat } from '../../types';
import { getIpcClient } from '../../ipc/IpcClient';
import { IPCChannelParams } from '../../../shared/ipc/channels';
```

### After (Clean Path Aliases)
```typescript
// ✅ Clean and easy to understand
import { Chat } from '@/types';
import { getIpcClient } from '@/ipc/IpcClient';
import { IPCChannelParams } from '@shared/ipc/channels';
```

## Common Imports

### Types
```typescript
import { Chat, Message, Task, Memory } from '@/types';
```

### IPC Client
```typescript
import { getIpcClient } from '@/ipc/IpcClient';
```

### Shared IPC Types
```typescript
import type { IPCChannelParams, IPCChannelReturns } from '@shared/ipc/channels';
import { createIpcHandler } from '@shared/ipc/handler';
```

### Redux
```typescript
import { useAppDispatch, useAppSelector } from '@/store/hooks';
import { fetchChats, createChat } from '@/store/slices/chatSlice';
```

### Components
```typescript
import ChatInput from '@/components/Chat/ChatInput';
import MessageList from '@/components/Chat/MessageList';
```

### Hooks
```typescript
import { useIpcClient } from '@/hooks/useIPC';
import { useVoice } from '@/hooks/useVoice';
```

## Benefits

1. **Readability** - Imports are self-documenting about where code lives
2. **Maintainability** - Moving files doesn't break imports
3. **Refactoring** - IDE can track and update aliases automatically
4. **Consistency** - Same import style everywhere
5. **No Mental Math** - Don't count `../` levels

## Adding New Aliases

If you need a new alias (e.g., for components):

1. **Update `tsconfig.json`:**
```json
"paths": {
  "@/*": ["./src/*"],
  "@shared/*": ["../shared/*"],
  "@components/*": ["./src/components/*"]  // New alias
}
```

2. **Update `vite.config.js`:**
```javascript
alias: {
  '@': path.resolve(__dirname, './src'),
  '@shared': path.resolve(__dirname, '../shared'),
  '@components': path.resolve(__dirname, './src/components'),  // New alias
}
```

3. **Restart dev server** to pick up changes

## IDE Support

- ✅ **VS Code** - Full support with IntelliSense
- ✅ **WebStorm** - Full support
- ✅ **TypeScript** - Native support
- ✅ **Vite** - Resolves at build time

## Migration Status

### ✅ Updated Files
- [x] `/src/renderer/src/ipc/IpcClient.ts` - Uses `@shared/*`
- [x] `/src/renderer/src/store/slices/chatSlice.ts` - Uses `@/*`
- [x] `/src/renderer/src/store/slices/memorySlice.ts` - Uses `@/*`
- [x] `/src/renderer/src/store/slices/tasksSlice.ts` - Uses `@/*`
- [x] `/src/renderer/src/hooks/useIPC.tsx` - Uses `@/*`

### 📝 To Update
Other files can be gradually migrated to use aliases when you work on them.

## Troubleshooting

### Imports Not Resolving
1. Check `tsconfig.json` has correct `baseUrl` and `paths`
2. Check `vite.config.js` has matching aliases
3. Restart TypeScript server in IDE
4. Restart Vite dev server

### IntelliSense Not Working
1. Reload VS Code window (Cmd/Ctrl + Shift + P → "Reload Window")
2. Check TypeScript version is up to date
3. Verify `tsconfig.json` is in correct directory

## Best Practices

1. **Use `@/` for internal code** - Components, hooks, utils, etc.
2. **Use `@shared/` for cross-process code** - IPC types, shared utilities
3. **Keep aliases simple** - Don't create too many, just a few key ones
4. **Be consistent** - Once you use an alias for something, use it everywhere

## Examples in Production

### Component Import
```typescript
// Before
import ChatInput from '../components/Chat/ChatInput';

// After
import ChatInput from '@/components/Chat/ChatInput';
```

### Type Import
```typescript
// Before
import { Chat } from '../../types';

// After
import { Chat } from '@/types';
```

### Shared Code Import
```typescript
// Before
import { IPCChannelParams } from '../../../shared/ipc/channels';

// After
import { IPCChannelParams } from '@shared/ipc/channels';
```
