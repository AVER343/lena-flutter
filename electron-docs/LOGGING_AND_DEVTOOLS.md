# Production Logging & Redux DevTools Guide

## Overview

LENA uses a **production-level logging system** with structured logging capabilities across both Main (backend) and Renderer (frontend) processes. This system replaces all `console.log` statements with proper, configurable logging.

---

## Logger Architecture

### Main Process Logger (`src/main/utils/logger.ts`)

Uses **electron-log** for robust, file-based logging with rotation.

#### Features:
- **File Logging**: Logs are written to `{userData}/logs/main.log`
- **Log Rotation**: Automatically rotates when log file exceeds 5MB
- **Environment-Aware**: Different log levels for dev vs production
- **Structured Context**: All logs can include JSON context objects
- **Specialized Methods**: Dedicated methods for IPC, DB, LLM, and service logging

#### Usage:

```typescript
import { logger } from './utils/logger';

// Basic logging
logger.info('Application started');
logger.warn('Configuration missing', { key: 'apiKey' });
logger.error('Database connection failed', { host: 'localhost' }, error);

// Specialized logging
logger.ipc('chat:get-all', { userId: 123 }, 42); // 42ms execution time
logger.db('SELECT * FROM users WHERE id = ?', 15, 1); // 15ms, 1 row
logger.llm('summarize', { modelName: 'llama3', tokens: 150 });
logger.service('ConversationAnalyzer', 'analyzeThread', { threadId: 'abc123' });
```

### Renderer Process Logger (`src/renderer/src/utils/logger.ts`)

Lightweight, browser-console-based logger for the React frontend.

#### Features:
- **Development/Production Modes**: Automatically adjusts verbosity
- **Structured Formatting**: Timestamps and context in every log
- **Redux Integration**: Special method for Redux action logging
- **Component Tracing**: Track React component lifecycle events

#### Usage:

```typescript
import { logger } from './utils/logger';

// Basic logging
logger.info('User logged in', { userId: 123 });
logger.error('API call failed', { endpoint: '/api/chats' }, error);

// Redux logging (called automatically by middleware)
logger.redux('chat/fetchChats/fulfilled', { count: 5 });

// Component logging
logger.component('ChatPage', 'mounted', { chatId: 'abc123' });

// IPC logging
logger.ipc('chat:get-all', { filters: {} });
```

---

## Log Levels

Both loggers support the following levels (in order of severity):

1. **ERROR**: Critical errors that need immediate attention
2. **WARN**: Warning messages for potentially problematic situations
3. **INFO**: General informational messages
4. **DEBUG**: Detailed debugging information (dev only)
5. **TRACE**: Very verbose tracing (dev only)

### Changing Log Level

**Main Process:**
```typescript
import { logger, LogLevel } from './utils/logger';

logger.setLevel(LogLevel.DEBUG); // Show debug and above
logger.setLevel(LogLevel.ERROR); // Only show errors
```

**Renderer Process:**
```typescript
import { logger, LogLevel } from './utils/logger';

logger.setLevel(LogLevel.TRACE); // Show everything
```

---

## Redux DevTools Integration

### Setup

Redux DevTools is automatically enabled in **development mode**. 

#### Installation:
1. Install [Redux DevTools Extension](https://chrome.google.com/webstore/detail/redux-devtools/lmhkpmbekcpmknklioeibfkpmmfibljd) for Chrome/Edge
2. Or install the [standalone app](https://github.com/reduxjs/redux-devtools/tree/main/packages/redux-devtools-app)

### Features Enabled:

- ✅ **Time Travel Debugging**: Step backward/forward through actions
- ✅ **Action Tracing**: See full stack traces for dispatched actions
- ✅ **State Inspection**: View computed state at any point in time
- ✅ **Action Dispatch**: Manually dispatch actions from DevTools
- ✅ **State Export/Import**: Save and load state snapshots
- ✅ **Action Reordering**: Drag actions to test different sequences
- ✅ **Persist State**: State persists across page reloads (dev mode)

### Using Redux DevTools:

1. **Open DevTools**: Right-click → Inspect → Redux tab
2. **View Actions**: See all dispatched actions in chronological order
3. **Inspect State**: Click any action to see state before/after
4. **Time Travel**: Use slider to move through action history
5. **Filter Actions**: Filter by action type (e.g., `chat/fetchChats`)
6. **Export State**: Save current state as JSON for bug reports

### Debugging Workflow:

**Scenario: Messages not showing in UI**

1. **Check Redux State**: Open DevTools → State tab → Inspect `chat.messages`
2. **Trace Actions**: Look for `chat/fetchChats/fulfilled` in Action tab
3. **Verify Payload**: Click action → Check if `payload` contains messages
4. **Time Travel**: Jump to action before the bug occurred
5. **Reproduce**: Step forward through actions to find the breaking point

---

## ⚠️ Important: Use the Right Tool for the Job

**For Redux State Debugging**: Use **Redux DevTools** (live object inspection, time travel, action replay)  
**For General Application Logging**: Use the `logger` utility (IPC calls, DB queries, LLM operations, component events)

**DO NOT** create custom middleware to log Redux state with JSON.stringify - Redux DevTools does this infinitely better with live object inspection.

---

## Migration Guide: Replacing console.* Calls

### Before (❌):
```typescript
console.log('Creating chat with title:', title);
console.error('Failed to fetch chats:', error);
console.warn('Using stub implementation');
```

### After (✅):
```typescript
import { logger } from './utils/logger';

logger.info('Creating chat', { title });
logger.error('Failed to fetch chats', { endpoint: '/api/chats' }, error);
logger.warn('Using stub implementation', { function: 'sendMessage' });
```

### Key Principles:
1. **Always include context objects** instead of string interpolation
2. **Pass errors as the 3rd parameter** for proper stack trace logging
3. **Use appropriate log levels**: `error` for failures, `warn` for issues, `info` for normal flow
4. **Avoid logging sensitive data** (passwords, API keys, tokens)

---

## Finding Log Files

### Main Process Logs:
```bash
# macOS
~/Library/Application Support/lena-assistant/logs/main.log

# Windows
%APPDATA%\lena-assistant\logs\main.log

# Linux
~/.config/lena-assistant/logs/main.log
```

### Programmatically:
```typescript
import { logger } from './utils/logger';

const logPath = logger.getLogPath();
console.log('Logs at:', logPath);
```

---

## Best Practices

### ✅ DO:
- Use structured context objects
- Log IPC calls with execution time
- Log database queries with timing and row counts
- Include relevant IDs (userId, chatId, etc.)
- Use appropriate log levels

### ❌ DON'T:
- Use `console.log()` directly (except in rare emergencies)
- Log sensitive user data (passwords, API keys)
- Log excessively in tight loops
- Stringify large objects (truncate first)
- Throw away error stack traces

---

## Production Considerations

### Log Retention:
- Main process logs rotate at **5MB** per file
- Old logs are preserved with `.1`, `.2` suffixes
- Consider implementing log cleanup for long-running apps

### Performance:
- Logging is **asynchronous** and non-blocking
- File I/O happens in background threads (electron-log)
- Minimal performance impact even at DEBUG level

### Privacy:
- Never log personally identifiable information (PII)
- Sanitize user input before logging
- Consider GDPR/CCPA compliance for log retention

---

## Troubleshooting

### Logs not appearing:
1. Check log level: `logger.setLevel(LogLevel.DEBUG)`
2. Verify log file path: `logger.getLogPath()`
3. Check file permissions on log directory

### Redux DevTools not showing:
1. Ensure development mode: `import.meta.env.DEV` should be `true`
2. Install Redux DevTools browser extension
3. Check browser console for errors

### Performance issues:
1. Reduce log level in production: `LogLevel.WARN`
2. Avoid logging in hot paths (render loops)
3. Truncate large objects before logging

---

## Example Integration

See **chatSlice.ts** for a complete example of console.* migration to structured logging.

**Before:**
```typescript
console.warn('sendMessage is not fully implemented yet');
console.error('Analysis failed:', payload);
```

**After:**
```typescript
logger.warn('sendMessage is not fully implemented yet - using stub', { 
    chatId, 
    contentLength: content.length 
});
logger.error('Analysis failed or returned invalid data', { 
    payload: action.payload 
});
```

---

**For more information, see:**
- [electron-log documentation](https://github.com/megahertz/electron-log)
- [Redux DevTools documentation](https://github.com/reduxjs/redux-devtools)
