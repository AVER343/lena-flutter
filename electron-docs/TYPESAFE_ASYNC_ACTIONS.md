# Type-Safe Async Actions - Complete Guide

## ✅ Implementation Complete!

The Redux async actions are now **fully type-safe** with granular state management!

## Features

### 1. Type-Safe Action States

Every async operation now tracks its state with full TypeScript support:

```typescript
type AsyncOperationState =
  | 'idle'          // Initial state
  | 'loading'       // Generic loading
  | 'success'       // Operation succeeded
  | 'error'         // Operation failed
  | 'updating'      // Updating existing data
  | 'deleting'      // Deleting data
  | 'initializing'  // Initial setup
  | 'ready'         // Ready for operations
  | 'streaming'     // Streaming data (LLM)
  | 'listening';    // Listening for input (voice)
```

### 2. Type-Safe Action Prefixes

No more string concatenation! Action types are now type-checked:

```typescript
// Before (error-prone):
createAsyncThunk('chat/fetchChats', ...)  // Easy to typo!

// After (type-safe):
createTypedAsyncThunk<Chat[], void>(
  'chat',      // ✅ Type-checked domain
  'fetchAll',  // ✅ Type-checked action
  async () => { ... }
)
```

**Action Domains:**
- `chat`, `memory`, `task`, `voice`, `config`, `llm`, `systemPrompt`

**Action Types:**
- `fetch`, `fetchAll`, `fetchById`, `create`, `update`, `delete`, etc.

### 3. Status Tracking Per Operation

Instead of a single `loading`/`error` state, each operation has its own status:

```typescript
interface ChatState {
  chats: Chat[];
  
  // Each operation has its own status!
  fetchStatus: AsyncOperationStatus;     // For fetchChats
  createStatus: AsyncOperationStatus;    // For createChat
  deleteStatus: AsyncOperationStatus;    // For deleteChat
  analyzeStatus: AsyncOperationStatus;   // For analyzeChat
}
```

### 4. Helper Functions

Clean, reusable status helpers:

```typescript
// Set to loading
state.fetchStatus = setLoadingStatus('loading');

// Set to success
state.createStatus = setSuccessStatus();

// Set to error
state.deleteStatus = setErrorStatus('Failed to delete');

// Set to specific loading state
state.analyzeStatus = setLoadingStatus('initializing');
```

## Usage Example

### Complete Slice Implementation

```typescript
import { createSlice } from '@reduxjs/toolkit';
import {
    createTypedAsyncThunk,
    createAsyncStatus,
    setLoadingStatus,
    setSuccessStatus,
    setErrorStatus,
    type AsyncOperationStatus
} from '@store/asyncTypes';

// State with per-operation status
interface ChatState {
    chats: Chat[];
    activeChat: Chat | null;
    
    fetchStatus: AsyncOperationStatus;
    createStatus: AsyncOperationStatus;
    deleteStatus: AsyncOperationStatus;
}

const initialState: ChatState = {
    chats: [],
    activeChat: null,
    
    fetchStatus: createAsyncStatus('idle'),
    createStatus: createAsyncStatus('idle'),
    deleteStatus: createAsyncStatus('idle'),
};

// Type-safe async thunks
export const fetchChats = createTypedAsyncThunk<Chat[], void>(
    'chat',
    'fetchAll',
    async () => {
        const ipc = getIpcClient();
        return await ipc.chatGetAll();
    }
);

export const createChat = createTypedAsyncThunk<Chat, string>(
    'chat',
    'create',
    async (title) => {
        const ipc = getIpcClient();
        const response = await ipc.chatCreate({ title });
        if (!response.success) throw new Error(response.error);
        return response.chat;
    }
);

const chatSlice = createSlice({
    name: 'chat',
    initialState,
    reducers: { /* ... */ },
    extraReducers: (builder) => {
        // fetchChats
        builder.addCase(fetchChats.pending, (state) => {
            state.fetchStatus = setLoadingStatus('loading');
        });
        builder.addCase(fetchChats.fulfilled, (state, action) => {
            state.fetchStatus = setSuccessStatus();
            state.chats = action.payload;
        });
        builder.addCase(fetchChats.rejected, (state, action) => {
            state.fetchStatus = setErrorStatus(
                action.error.message || 'Failed to fetch chats'
            );
        });

        // createChat
        builder.addCase(createChat.pending, (state) => {
            state.createStatus = setLoadingStatus('initializing');
        });
        builder.addCase(createChat.fulfilled, (state, action) => {
            state.createStatus = setSuccessStatus();
            state.chats.unshift(action.payload);
        });
        builder.addCase(createChat.rejected, (state, action) => {
            state.createStatus = setErrorStatus(
                action.error.message || 'Failed to create chat'
            );
        });
    }
});
```

### In Components

```typescript
function ChatPage() {
    const dispatch = useAppDispatch();
    const { chats, fetchStatus, createStatus } = useAppSelector(state => state.chat);

    // Check specific operation status
    if (fetchStatus.state === 'loading') {
        return <LoadingSpinner message="Loading chats..." />;
    }

    if (fetchStatus.state === 'error') {
        return <Error message={fetchStatus.error} />;
    }

    const handleCreateChat = async () => {
        await dispatch(createChat('New Chat'));
        
        // Check if it succeeded
        if (createStatus.state === 'success') {
            console.log('Chat created!');
        }
    };

    return (
        <div>
            {chats.map(chat => <ChatItem key={chat.id} chat={chat} />)}
            <button 
                onClick={handleCreateChat}
                disabled={createStatus.state === 'initializing'}
            >
                {createStatus.state === 'initializing' ? 'Creating...' : 'New Chat'}
            </button>
        </div>
    );
}
```

## Benefits

### 1. Type Safety ✅
```typescript
// ❌ Before: Easy to make typos
createAsyncThunk('chet/fetchChats', ...)  // Typo!

// ✅ After: TypeScript catches errors
createTypedAsyncThunk('chet', 'fetchAll', ...)  // Error: 'chet' is not valid!
```

### 2. Granular Status Tracking ✅
```typescript
// ❌ Before: Single loading state
if (loading) return <Spinner />;  // Loading what??

// ✅ After: Specific status per operation
if (fetchStatus.state === 'loading') return <Spinner message="Loading chats..." />;
if (createStatus.state === 'initializing') return <Spinner message="Creating chat..." />;
if (deleteStatus.state === 'deleting') return <Spinner message="Deleting..." />;
```

### 3. Better UX ✅
```typescript
// Show different UI based on operation state
{analyzeStatus.state === 'streaming' && <StreamingIndicator />}
{deleteStatus.state === 'deleting' && <DeletingAnimation />}
{fetchStatus.state === 'error' && <ErrorBanner message={fetchStatus.error} />}
```

### 4. Cleaner Code ✅
```typescript
// ❌ Before: Manual string construction
const FETCH_CHATS = 'chat/fetchChats';
createAsyncThunk(FETCH_CHATS, ...)

// ✅ After: Automatic, type-safe
createTypedAsyncThunk('chat', 'fetchAll', ...)
// Generates: "chat/fetchAll"
```

## Migration Checklist

For each slice:

- [ ] Import async helpers from `@store/asyncTypes`
- [ ] Define per-operation status fields in state
- [ ] Initialize statuses with `createAsyncStatus('idle')`
- [ ] Convert `createAsyncThunk` to `createTypedAsyncThunk`
- [ ] Update reducers to use `setLoadingStatus`, `setSuccessStatus`, `setErrorStatus`
- [ ] Remove generic `loading` and `error` fields
- [ ] Update components to check specific operation statuses

## Completed Slices

- ✅ **chatSlice** - Fully migrated with all 5 operations
- ⏳ **memorySlice** - Pending migration
- ⏳ **tasksSlice** - Pending migration

## Files

- `/src/store/asyncTypes.ts` - Type-safe async action system
- `/src/store/slices/chatSlice.ts` - Example implementation
- `/docs/TYPESAFE_ASYNC_ACTIONS.md` - This guide

## Next Steps

1. **Migrate memorySlice** - Apply same pattern
2. **Migrate tasksSlice** - Apply same pattern
3. **Update Components** - Use specific operation statuses
4. **Add Loading States** - Show different UI per operation state
5. **Error Handling** - Display specific errors per operation

Your async actions are now **fully type-safe** and **production-ready**! 🎉
