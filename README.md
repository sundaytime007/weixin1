# AI WeChat — AI Personality Chat App

A Flutter app that wraps your fine-tuned AI model in a WeChat-faithful UI.
Supports **Android**, **iOS**, and **Web** (responsive desktop layout).

---

## Architecture at a glance

```
lib/
├── config/app_config.dart        ← Change API URL, bot name, avatars here
├── theme/app_theme.dart          ← WeChat colour palette
├── models/message.dart           ← Message data model
├── services/
│   ├── api_service.dart          ← HTTP → FastAPI backend (Dio)
│   └── storage_service.dart      ← Local persistence (SharedPreferences)
├── providers/chat_provider.dart  ← State management (Provider)
├── widgets/
│   ├── avatar_widget.dart        ← Bot / user avatars
│   ├── message_bubble.dart       ← Chat bubbles (green/white, error state)
│   ├── typing_indicator.dart     ← Animated "…" dots
│   └── chat_input_bar.dart       ← Input bar with send button
├── pages/
│   ├── home_page.dart            ← Mobile: 4-tab WeChat shell
│   ├── chat_list_page.dart       ← Conversation list (single AI contact)
│   ├── chat_body.dart            ← Reusable message list + input (shared)
│   ├── chat_page.dart            ← Mobile: full-screen chat
│   └── profile_page.dart         ← "我" profile + settings
└── layout/desktop_layout.dart    ← Web/desktop: split-screen layout
```

---

## Quick start

### 1. Install Flutter

Follow https://docs.flutter.dev/get-started/install
Minimum Flutter 3.19 / Dart 3.3 required.

### 2. Generate native platform files

```bash
cd /path/to/ai_wechat
flutter create --platforms=android,ios,web .
```

> This generates `android/`, `ios/`, `web/` scaffolding **without** overwriting
> the `lib/` source files you already have.

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure the app

Edit **`lib/config/app_config.dart`**:

| Field | Description |
|---|---|
| `apiBaseUrl` | FastAPI backend URL (default `http://localhost:8000`) |
| `botName` | Display name shown in the chat |
| `userId` | Sent to the backend with every request |
| `botAvatarAsset` | Path to bot avatar PNG in `assets/images/` |
| `userAvatarAsset` | Path to your own avatar PNG |

### 5. Run

```bash
# Mobile (connect a device or emulator first)
flutter run

# Web
flutter run -d chrome

# Web — production build
flutter build web
```

---

## API Protocol

### Request  `POST /chat`

```json
{
  "user_id": "user_001",
  "message_content": "你好！",
  "timestamp": "2024-01-01T12:00:00.000Z"
}
```

### Response

```json
{
  "bot_response": "你好！有什么我可以帮你的吗？",
  "emotion_tag": "neutral"
}
```

`emotion_tag` is **optional** — leave it out if your model doesn't produce it.

---

## Minimal FastAPI backend

```python
# backend/main.py
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from datetime import datetime

app = FastAPI()

# ── CORS (required for Flutter Web) ──────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],          # Tighten in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class ChatRequest(BaseModel):
    user_id: str
    message_content: str
    timestamp: datetime

class ChatResponse(BaseModel):
    bot_response: str
    emotion_tag: str | None = None

@app.post("/chat", response_model=ChatResponse)
async def chat(req: ChatRequest) -> ChatResponse:
    # TODO: replace with your fine-tuned model call
    reply = f"收到你的消息：{req.message_content}"
    return ChatResponse(bot_response=reply, emotion_tag="neutral")
```

```bash
pip install fastapi uvicorn
uvicorn main:app --reload --port 8000
```

---

## Customising avatars

1. Place your PNG files in `assets/images/`.
2. Uncomment the `assets:` section in `pubspec.yaml`.
3. Set `AppConfig.botAvatarAsset = 'assets/images/bot.png'` (and `userAvatarAsset`).

---

## Features

| Feature | Status |
|---|---|
| WeChat-faithful UI (colours, bubbles, spacing) | ✅ |
| Single AI contact list | ✅ |
| "对方正在输入…" typing indicator | ✅ |
| Async API with 1.5 s typing delay | ✅ |
| Failed message retry (red ❗ tap) | ✅ |
| Local persistence (SharedPreferences) | ✅ |
| Desktop split-screen layout (web) | ✅ |
| CORS-ready API headers | ✅ |
| Configurable avatars & bot name | ✅ |
| Emotion tag badge on bot messages | ✅ |
