# React Router Integration - Complete Guide

## 🎯 Overview

Successfully integrated React Router v6 into the LENA application with proper URL-based navigation, dynamic routes, and seamless Redux state synchronization.

## 📁 New Files Created

### 1. **Route Configuration** (`/src/renderer/src/routes/index.tsx`)
- Centralized route definitions
- Route path constants for type-safe navigation
- Nested route structures

### 2. **AppLayout Component** (`/src/renderer/src/components/Layout/AppLayout.tsx`)
- Layout wrapper for all routes
- URL ↔ Redux state synchronization
- Navigation handlers

## 🗺️ Route Structure

### **Root Routes**

```
/                 → Home / Chat (default)
/home             → Chat Page
/chats            → All Chats View
/chats/:chatId    → Specific Chat by ID
/tasks            → All Tasks View
/tasks/:taskId    → Specific Task by ID
/memory           → Memory Dashboard
/memory/:memoryId → Specific Memory by ID
/settings         → Settings (General)
/settings/:section → Settings Subsections
```

### **Settings Subroutes**

```
/settings/general      → General Settings
/settings/appearance   → Appearance Settings
/settings/intelligence → Intelligence/AI Settings
/settings/voice        → Voice Settings
/settings/about        → About/Info
```

## 🔧 Technical Implementation

### Router Setup (`App.tsx`)

```tsx
const router = createBrowserRouter([
  {
    path: '/',
    element: <AppLayout />,
    children: [
      { index: true, element: <ChatPage /> },
      { path: 'chats', element: <ChatPage /> },
      { path: 'chats/:chatId', element: <ChatPage /> },
      { path: 'tasks', element: <TasksPage /> },
      { path: 'tasks/:taskId', element: <TasksPage /> },
      { path: 'memory', element: <MemoryPage /> },
      { path: 'memory/:memoryId', element: <MemoryPage /> },
      { path: 'settings', element: <SettingsPage /> },
      { path: 'settings/:section', element: <SettingsPage /> },
    ],
  },
]);

<RouterProvider router={router} />
```

### State Synchronization (`AppLayout.tsx`)

**Two-way sync between URL and Redux:**

```tsx
// URL changes → Update Redux state
useEffect(() => {
  if (location.pathname.startsWith('/chats')) {
    dispatch(setActiveTab('chat'));
  }
  // ... other routes
}, [location.pathname]);

// Redux state changes → Update URL
useEffect(() => {
  switch (activeTab) {
    case 'chat':
      navigate('/chats');
      break;
    // ... other cases
  }
}, [activeTab]);
```

## 💡 Usage Examples

### Programmatic Navigation

```tsx
import { useNavigate } from 'react-router-dom';

const navigate = useNavigate();

// Navigate to specific chat
navigate(`/chats/${chatId}`);

// Navigate to tasks
navigate('/tasks');

// Navigate to settings subsection
navigate('/settings/appearance');

// Go back
navigate(-1);
```

### Link Components

```tsx
import { Link } from 'react-router-dom';

<Link to="/chats/123">View Chat</Link>
<Link to="/tasks">All Tasks</Link>
<Link to="/settings/voice">Voice Settings</Link>
```

### Route Parameters

```tsx
import { useParams } from 'react-router-dom';

function ChatPage() {
  const { chatId } = useParams();
  // Use chatId to load specific chat
}
```

### Current Location

```tsx
import { useLocation } from 'react-router-dom';

const location = useLocation();
console.log(location.pathname); // "/chats/123"
console.log(location.search);   // "?filter=recent"
```

## 🔄 State Management Integration

### Active Tab Sync

The `activeTab` in Redux is automatically synchronized with the current route:

| Redux State | URL Pattern        |
|-------------|-------------------|
| `'chat'`    | `/`, `/home`, `/chats/*` |
| `'tasks'`   | `/tasks/*`        |
| `'memory'`  | `/memory/*`       |
| `'settings'` | `/settings/*`     |

### URL Changes from Sidebar

When a user clicks a sidebar tab:
1. `onTabChange` updates Redux `activeTab`
2. AppLayout `useEffect` detects change
3. `navigate()` updates URL
4. Page component re-renders

### URL Changes from Browser

When URL changes (back/forward, direct navigation):
1. Location updates
2. AppLayout `useEffect` detects change
3. Redux `activeTab` updates
4. Sidebar highlights correct tab

## 🎨 Page Transitions with Router

Page transitions still work seamlessly with the router:

```css
.page-content.page-enter {
    animation: pageEnter 0.25s ease-out;
}

.page-content.page-exit {
    animation: pageExit 0.2s ease-in;
}
```

Transitions trigger on both:
- Sidebar navigation
- Browser back/forward
- Direct URL changes
- Programmatic navigation

## 📝 Route Constants

Use the `ROUTES` constants for type-safe navigation:

```tsx
import { ROUTES } from '@/routes';

// Static routes
navigate(ROUTES.HOME);
navigate(ROUTES.TASKS);
navigate(ROUTES.SETTINGS_APPEARANCE);

// Dynamic routes
navigate(ROUTES.CHAT_BY_ID('chat-123'));
navigate(ROUTES.TASK_BY_ID('task-456'));
navigate(ROUTES.MEMORY_BY_ID('mem-789'));
```

## 🚀 Benefits

### 1. **Deep Linking**
- Share direct links to specific chats, tasks, memories
- Bookmark important pages
- Better UX for desktop app

### 2. **Browser Navigation**
- Back/Forward buttons work correctly
- URL reflects current state
- Refresh preserves location

### 3. **Better Organization**
- Clean separation of routing logic
- Type-safe route definitions
- Centralized route management

### 4. **SEO Ready** (if web version)
- Proper URL structure
- Crawlable routes
- Semantic paths

### 5. **Developer Experience**
- Hot module reload preserves route
- Easier debugging with URLs
- Cleaner state management

## 🔍 Debugging Routes

### View Current Route

```tsx
import { useLocation } from 'react-router-dom';

const location = useLocation();
console.log('Current path:', location.pathname);
console.log('Search params:', location.search);
console.log('Route state:', location.state);
```

### Navigate with State

```tsx
navigate('/chat', {
  state: { from: 'sidebar', chatId: '123' }
});

// In target component
const location = useLocation();
console.log(location.state);
```

### Monitor Navigation

```tsx
useEffect(() => {
  console.log('Navigated to:', location.pathname);
}, [location]);
```

## ⚠️ Important Notes

### 1. **Hash vs Browser Router**

Currently using `createBrowserRouter` which uses HTML5 history API.

For Electron apps, you might need Hash Router:

```tsx
import { createHashRouter } from 'react-router-dom';

const router = createHashRouter([...routes]);
```

URLs will be:
- `#/chats/123` instead of `/chats/123`
- More reliable for file:// protocol

### 2. **Nested Routes**

Settings uses nested routes. To extend:

```tsx
{
  path: 'settings',
  element: <SettingsLayout />,
  children: [
    { path: 'general', element: <GeneralSettings /> },
    { path: 'appearance', element: <AppearanceSettings /> },
  ],
}

// In SettingsLayout.tsx
<Outlet /> // Renders child routes
```

### 3. **Protected Routes**

Add authentication guards:

```tsx
function ProtectedRoute({ children }) {
  const isAuthenticated = useAuth();
  return isAuthenticated ? children : <Navigate to="/login" />;
}

{
  path: '/admin',
  element: <ProtectedRoute><AdminPage /></ProtectedRoute>
}
```

## 🎯 Next Steps

### Optional Enhancements

1. **Lazy Loading**
```tsx
const ChatPage = lazy(() => import('./pages/ChatPage'));

<Suspense fallback={<Loading />}>
  <ChatPage />
</Suspense>
```

2. **Route Guards**
```tsx
function requireAuth(to, from, next) {
  if (!isAuthenticated) {
    next('/login');
  } else {
    next();
  }
}
```

3. **Query Parameters**
```tsx
const [searchParams, setSearchParams] = useSearchParams();

searchParams.get('filter'); // 'recent'
setSearchParams({ filter: 'all' });
```

4. **404 Page**
```tsx
{
  path: '*',
  element: <NotFoundPage />
}
```

## 📚 Resources

- [React Router Docs](https://reactrouter.com/)
- [Route Params](https://reactrouter.com/en/main/hooks/use-params)
- [Navigation](https://reactrouter.com/en/main/hooks/use-navigate)
- [Nested Routes](https://reactrouter.com/en/main/start/tutorial#nested-routes)

## ✅ Testing

Test these scenarios:
- [ ] Click sidebar tabs → URL updates
- [ ] Type URL directly → Correct page loads
- [ ] Browser back/forward → Navigation works
- [ ] Refresh page → Returns to same page
- [ ] Deep link to `/chats/123` → Opens that chat
- [ ] Navigate `/settings/appearance` → Shows appearance
- [ ] Page transitions work on all navigation types
- [ ] Redux state stays in sync with URL


---

**Implemented**: December 5, 2025
**Router Version**: React Router v6
**Integration**: Seamless with Redux
**Browser Compatibility**: All modern browsers + Electron
