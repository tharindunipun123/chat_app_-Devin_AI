# Real-Time Chat Application

A full-stack real-time chat application built with **Flutter** (frontend) and **Node.js + Express + Socket.io** (backend), using **MongoDB** for data persistence. Features a WhatsApp-style UI with real-time messaging, typing indicators, online status tracking, and more.

---

## Features

### Frontend (Flutter)
- User authentication (Login / Register) with JWT
- WhatsApp-style chat UI design
- Real-time messaging via Socket.io
- One-to-one chat support
- User list with online/offline status indicators
- Profile page (update name, photo)
- Message types: Text and Image
- Message timestamps
- Read/unread status indicators (single tick, double tick, blue tick)
- Typing indicators
- Splash screen with auto-login
- Pull-to-refresh conversations

### Backend (Node.js)
- Express.js REST API server
- MongoDB with Mongoose ODM
- JWT authentication system
- Socket.io for real-time bidirectional communication
- Secure password hashing with bcrypt (12 rounds)
- File upload support (profile images, message images) via Multer
- Online user tracking
- Message delivery & read status
- Clean MVC folder structure
- Environment variables via dotenv

---

## Folder Structure

```
realtime-chat-app/
├── README.md
├── backend/                          # Node.js Backend
│   ├── package.json
│   ├── server.js                     # Entry point - Express + Socket.io server
│   ├── .env                          # Environment variables
│   ├── .env.example                  # Example environment config
│   ├── .gitignore
│   ├── config/
│   │   └── db.js                     # MongoDB connection configuration
│   ├── controllers/
│   │   ├── authController.js         # Auth logic (register, login, profile)
│   │   ├── messageController.js      # Message CRUD operations
│   │   └── userController.js         # User management operations
│   ├── middleware/
│   │   └── auth.js                   # JWT authentication middleware
│   ├── models/
│   │   ├── Message.js                # Message Mongoose schema
│   │   └── User.js                   # User Mongoose schema
│   ├── routes/
│   │   ├── authRoutes.js             # /auth routes
│   │   ├── messageRoutes.js          # /messages routes
│   │   └── userRoutes.js             # /users routes
│   ├── socket/
│   │   └── socketHandler.js          # Socket.io event handlers
│   ├── uploads/                      # Uploaded files directory
│   │   └── .gitkeep
│   └── utils/
│       └── generateToken.js          # JWT token generation utility
│
└── frontend/                         # Flutter Frontend
    ├── pubspec.yaml                  # Flutter dependencies
    ├── lib/
    │   ├── main.dart                 # App entry point + splash screen
    │   ├── config/
    │   │   └── app_config.dart       # API URLs and endpoint configuration
    │   ├── models/
    │   │   ├── user_model.dart       # User data model
    │   │   ├── message_model.dart    # Message data model
    │   │   └── conversation_model.dart # Conversation data model
    │   ├── providers/
    │   │   ├── auth_provider.dart    # Authentication state management
    │   │   └── chat_provider.dart    # Chat & messaging state management
    │   ├── screens/
    │   │   ├── login_screen.dart     # Login page
    │   │   ├── register_screen.dart  # Registration page
    │   │   ├── home_screen.dart      # Conversations list (home)
    │   │   ├── users_screen.dart     # User list / contacts
    │   │   ├── chat_screen.dart      # Chat conversation view
    │   │   └── profile_screen.dart   # User profile page
    │   ├── services/
    │   │   ├── api_service.dart      # HTTP API client
    │   │   ├── socket_service.dart   # Socket.io client wrapper
    │   │   └── storage_service.dart  # Local storage (SharedPreferences)
    │   ├── utils/
    │   │   ├── theme.dart            # App theme & colors
    │   │   └── time_utils.dart       # Date/time formatting utilities
    │   └── widgets/
    │       └── message_bubble.dart   # Chat message bubble widget
    └── test/
        └── widget_test.dart          # Widget tests
```

---

## Prerequisites

- **Node.js** v18+ and npm
- **MongoDB** (local or Atlas cloud)
- **Flutter SDK** 3.x (latest stable)
- **Android Studio** or **VS Code** with Flutter extension
- An Android emulator, iOS simulator, or physical device

---

## Setup Instructions

### 1. Backend Setup

```bash
# Navigate to backend directory
cd backend

# Install dependencies
npm install

# Configure environment variables
cp .env.example .env
# Edit .env with your MongoDB URI and JWT secret

# Start the server
npm start
# or for development
npm run dev
```

The server will start on `http://localhost:5000` by default.

### 2. Frontend Setup

```bash
# Navigate to frontend directory
cd frontend

# Install Flutter dependencies
flutter pub get

# Configure the backend URL
# Edit lib/config/app_config.dart
# - For Android emulator: http://10.0.2.2:5000
# - For iOS simulator: http://localhost:5000
# - For physical device: http://YOUR_MACHINE_IP:5000

# Run the app
flutter run
```

### 3. MongoDB Setup

**Option A: Local MongoDB**
```bash
# Install MongoDB Community Edition
# Start MongoDB service
mongod --dbname realtime_chat
```

**Option B: MongoDB Atlas (Cloud)**
1. Create a free cluster at [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Get your connection string
3. Update `MONGODB_URI` in `backend/.env`

---

## API Documentation

### Base URL
```
http://localhost:5000
```

### Authentication

#### Register
```http
POST /auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123"
}

Response (201):
{
  "message": "User registered successfully",
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "_id": "...",
    "name": "John Doe",
    "email": "john@example.com",
    "profileImage": "",
    "onlineStatus": false
  }
}
```

#### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}

Response (200):
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": { ... }
}
```

#### Get Profile
```http
GET /auth/profile
Authorization: Bearer <token>

Response (200):
{
  "user": {
    "_id": "...",
    "name": "John Doe",
    "email": "john@example.com",
    "profileImage": "",
    "onlineStatus": true
  }
}
```

### Users

#### Get All Users
```http
GET /users
Authorization: Bearer <token>

Response (200):
{
  "users": [
    {
      "_id": "...",
      "name": "Jane Smith",
      "email": "jane@example.com",
      "profileImage": "",
      "onlineStatus": true,
      "lastSeen": "2024-01-01T00:00:00.000Z"
    }
  ]
}
```

#### Get User by ID
```http
GET /users/:id
Authorization: Bearer <token>

Response (200):
{
  "user": { ... }
}
```

#### Update Profile
```http
PUT /users/profile
Authorization: Bearer <token>
Content-Type: multipart/form-data

Fields:
  name: "New Name"
  profileImage: <file> (optional)

Response (200):
{
  "message": "Profile updated successfully",
  "user": { ... }
}
```

### Messages

#### Get Conversations
```http
GET /messages/conversations
Authorization: Bearer <token>

Response (200):
{
  "conversations": [
    {
      "_id": "userId",
      "lastMessage": { ... },
      "unreadCount": 2,
      "userInfo": {
        "name": "Jane Smith",
        "email": "jane@example.com",
        "profileImage": "",
        "onlineStatus": true
      }
    }
  ]
}
```

#### Get Messages with User
```http
GET /messages/:userId
Authorization: Bearer <token>

Response (200):
{
  "messages": [
    {
      "_id": "...",
      "senderId": { "_id": "...", "name": "John", "profileImage": "" },
      "receiverId": { "_id": "...", "name": "Jane", "profileImage": "" },
      "message": "Hello!",
      "type": "text",
      "seen": false,
      "delivered": true,
      "createdAt": "2024-01-01T00:00:00.000Z"
    }
  ]
}
```

#### Send Message
```http
POST /messages
Authorization: Bearer <token>
Content-Type: application/json

{
  "receiverId": "userId",
  "message": "Hello!",
  "type": "text"
}

Response (201):
{
  "message": { ... }
}
```

#### Mark Messages as Seen
```http
PUT /messages/seen/:senderId
Authorization: Bearer <token>

Response (200):
{
  "message": "Messages marked as seen"
}
```

---

## Socket.io Events

### Client -> Server

| Event | Payload | Description |
|-------|---------|-------------|
| `send_message` | `{ receiverId, message, type }` | Send a message |
| `typing` | `{ receiverId }` | Notify typing started |
| `stop_typing` | `{ receiverId }` | Notify typing stopped |
| `message_seen` | `{ senderId }` | Mark messages as read |
| `message_delivered` | `{ messageId }` | Confirm message delivery |

### Server -> Client

| Event | Payload | Description |
|-------|---------|-------------|
| `receive_message` | Message object | New message received |
| `message_sent` | Message object | Confirmation of sent message |
| `user_typing` | `{ userId, isTyping }` | Typing indicator |
| `user_online` | `{ userId, onlineStatus }` | User came online |
| `user_offline` | `{ userId, onlineStatus, lastSeen }` | User went offline |
| `online_users` | `[userId, ...]` | List of online users |
| `messages_seen` | `{ readerId }` | Messages were read |
| `delivery_status` | `{ messageId, delivered }` | Delivery confirmation |
| `message_error` | `{ error }` | Error sending message |

### Socket Authentication
Connect with auth token:
```javascript
const socket = io('http://localhost:5000', {
  auth: { token: 'your_jwt_token' }
});
```

---

## Database Schema

### Users Collection
| Field | Type | Description |
|-------|------|-------------|
| name | String | User's display name (2-50 chars) |
| email | String | Unique email address |
| password | String | Bcrypt hashed password (select: false) |
| profileImage | String | Path to profile image |
| onlineStatus | Boolean | Whether user is currently online |
| lastSeen | Date | Last activity timestamp |
| createdAt | Date | Account creation date |
| updatedAt | Date | Last update date |

### Messages Collection
| Field | Type | Description |
|-------|------|-------------|
| senderId | ObjectId (ref: User) | Message sender |
| receiverId | ObjectId (ref: User) | Message receiver |
| message | String | Message content or image path |
| type | String (enum) | "text" or "image" |
| seen | Boolean | Whether message was read |
| delivered | Boolean | Whether message was delivered |
| createdAt | Date | Message timestamp |
| updatedAt | Date | Last update timestamp |

---

## Environment Variables

### Backend (.env)
```env
PORT=5000                                    # Server port
MONGODB_URI=mongodb://localhost:27017/realtime_chat  # MongoDB connection string
JWT_SECRET=your_jwt_secret_key               # JWT signing secret
JWT_EXPIRES_IN=7d                            # Token expiration time
```

---

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Frontend | Flutter 3.x (Dart) |
| Backend | Node.js + Express.js |
| Database | MongoDB + Mongoose |
| Real-time | Socket.io |
| Auth | JWT + bcrypt |
| State Mgmt | Provider |
| HTTP Client | http package |
| Storage | SharedPreferences |
| File Upload | Multer |

---

## License

MIT
