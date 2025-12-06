# Chat Welcome Component Spec

This document details the design and behavior of the "Empty State" or "Welcome Screen" for the Chat feature.

## 1. 🎨 Visual Design

### Layout Structure
- **Container**: Centered in the main view, max-width `600px`.
- **Bot Icon**: Large (`80px`) circular avatar with a gradient background.
    - Animation: "Floating" (translateY -10px <-> 0) over `3s`.
- **Title**: "Welcome to LENA"
- **Subtitle**: "Your Personal AI Assistant"
- **Tip Card**: A rotating carousel of helpful tips.
    - Height: `120px`
    - Animation: Fade out, slide up, change content, fade in.

### Theme Colors (Flutter `ThemeData` mapping)
- **Background**: `colorScheme.surface`
- **Accent**: `colorScheme.primary` (Indigo/Purple)
- **Shadows**: `BoxShadow(color: Colors.black12, blurRadius: 24, offset: Offset(0, 12))`

## 2. 🎡 Rotating Tips (Carousel)

The Welcome screen should cycle through these 8 tips every 5 seconds:

1.  **Voice Activation**: "Say Hey LENA to activate voice mode instantly"
2.  **Smart Memory**: "Your memories grow as we chat—I personalize based on your history"
3.  **Adaptive Personas**: "Switch my persona anytime—friendly, professional, strict, mentor, or fun"
4.  **Organized Conversations**: "Start a new chat to organize conversations separately"
5.  **Auto-Learning**: "Ask me to remember anything—I'll store it as a Memory automatically"
6.  **Smart Suggestions**: "Try: 'Summarize my last 10 chats' or 'Help me plan my week'"
7.  **Context-Aware**: "I learn context from your conversations to make replies smarter"
8.  **Fresh Start**: "Need a fresh start? Create a new chat thread from the sidebar"

## 3. 🎬 Animations & Micro-interactions

### 3.1 Initial Load
- **Scale In**: Container grows from `0.95` to `1.0` and Opacity `0` to `1` over `400ms`.
- **Curve**: `Curves.easeOutCubic`.

### 3.2 Hover Effects
- **Tip Card**: On mouse hover (Desktop), lift slightly (`translateY -2px`) and increase shadow elevation.

### 3.3 Indicators
- **Dots**: Row of dots below the card. Active dot expands in width (e.g., `8px` -> `24px`) with an animated transition.

## 4. 🧱 Flutter Widget Implementation

**Proposed Path**: `lib/features/chat/presentation/widgets/chat_welcome_view.dart`

**Structure**:
```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    FloatingBotIcon(), // Custom widget with AnimationController
    SizedBox(height: 24),
    Text("Welcome to LENA", style: Theme.of(context).textTheme.displaySmall),
    SizedBox(height: 8),
    Text("Your Personal AI Assistant", style: Theme.of(context).textTheme.bodyLarge),
    SizedBox(height: 48),
    TipCarouselCard(tips: allTips), // Handles rotation logic
    SizedBox(height: 24),
    CarouselIndicators(), // Row of AnimatedContainers
  ],
)
```
