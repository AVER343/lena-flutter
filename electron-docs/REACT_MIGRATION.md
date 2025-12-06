# LENA - React Frontend Migration

## Overview
The frontend has been successfully migrated from vanilla HTML/CSS/JS to React using Vite.

## Folder Structure

```
src/renderer/
├── src/
│   ├── components/
│   │   ├── Layout/
│   │   │   ├── Sidebar.jsx         # Navigation sidebar
│   │   │   └── Header.jsx          # App header
│   │   ├── Chat/
│   │   │   ├── ChatMessage.jsx     # Individual chat message
│   │   │   └── ChatInput.jsx       # Message input with voice
│   │   ├── Tasks/
│   │   │   ├── TaskItem.jsx        # Task list item
│   │   │   └── TaskModal.jsx       # Create/edit task modal
│   │   ├── Memory/
│   │   │   └── MemoryItem.jsx      # Memory list item
│   │   └── Shared/
│   │       └── Modal.jsx           # Reusable modal component
│   ├── hooks/
│   │   ├── useIPC.js              # IPC communication abstraction
│   │   └── useVoice.js            # Voice recording logic
│   ├── pages/
│   │   ├── ChatPage.jsx           # Chat interface
│   │   ├── TasksPage.jsx          # Task management
│   │   ├── MemoryPage.jsx         # Personal memory
│   │   └── SettingsPage.jsx       # App settings
│   ├── App.jsx                     # Main app component
│   ├── App.css                     # Global styles (from original styles.css)
│   └── main.jsx                    # React entry point
├── index.html                      # Vite HTML entry
└── vite.config.js                  # Vite configuration
```

## Development

### Running the App

```bash
npm run dev
```

This command will:
1. Start the Vite dev server on port 5173
2. Wait for Vite to be ready
3. Launch Electron with the React frontend

### Building for Production

```bash
npm run build
```

This will:
1. Build the React app into `src/renderer/dist/`
2. Package the Electron app with the built frontend

## Key Features

### IPC Communication
All Electron IPC calls are abstracted through custom hooks in `hooks/useIPC.js`:

```javascript
// Example usage
import { useTaskManagement } from '../hooks/useIPC';

const { createTask, getTasks, updateTask } = useTaskManagement();
```

### State Management
- Uses React's `useState` and `useEffect`
- No external state management library (simple Context API if needed)

### Styling
- Original CSS has been preserved in `App.css`
- All CSS variables and theming remain functional
- Icons migrated to `react-icons` package

## Backend Integration

The backend (`src/ai`, `src/database`, `src/voice`, `src/tasks`) remains **completely untouched**. The React frontend communicates via the existing IPC channels:

- `send-voice-message`
- `create-task`, `get-tasks`, `update-task`
- `save-memory`, `get-memories`, `delete-memory`
- `get-config`, `save-config`

## Migration Notes

### What Changed
✅ Frontend converted to React components
✅ Vite build system integrated
✅ React Icons replaces Font Awesome `<i>` tags
✅ State management with React hooks
✅ Modular component structure

### What Stayed the Same
✅ Backend logic (AI, Database, Voice, Tasks)
✅ IPC channel names and signatures
✅ CSS styling (design system)
✅ App functionality
✅ Electron configuration

## Next Steps

### File Upload Feature
To add file uploads, you'll need to:

1. **Add IPC Handler in `src/main.js`**:
```javascript
ipcMain.handle('upload-file', async (event, filePath) => {
  // File handling logic
});
```

2. **Create Upload Component**:
```jsx
// src/renderer/src/components/Shared/FileUpload.jsx
import { useState } from 'react';
const { ipcRenderer } = window.require('electron');

export function FileUpload({ onUpload }) {
  const handleFileSelect = async () => {
    const result = await ipcRenderer.invoke('upload-file', filePath);
    onUpload(result);
  };
  
  return <input type="file" onChange={handleFileSelect} />;
}
```

3. **Integrate into Memory or Chat pages** as needed

## Troubleshooting

### Vite Server Won't Start
- Check if port 5173 is available
- Run `cd src/renderer && npm run dev` separately to debug

### Electron Can't Find Window.require
- Ensure `nodeIntegration: true` is set in `main.js`
- Verify `contextIsolation: false` is set

### Styles Not Loading
- Confirm `App.css` is imported in `App.jsx`
- Check browser console for CSS errors
