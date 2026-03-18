# Expense Tracker — Mobile Demo (Flutter + gRPC)

A minimal Flutter mobile client that connects to the [Expense Tracker](https://github.com/DigitLock/expense-tracker) backend via **gRPC**, demonstrating dual-protocol architecture: web client communicates via REST, mobile client via gRPC — both sharing the same repository layer.

Built as a demo for technical interviews to showcase hands-on gRPC experience with real client-server communication.

## Architecture

```
┌─────────────────────┐       gRPC / protobuf       ┌────────────────────────┐
│  Flutter Mobile App  │ ────────────────────────── │  Go Backend            │
│  (this repo)         │       :50051 plaintext      │  ├─ gRPC server        │
└─────────────────────┘                              │  ├─ REST server        │
                                                     │  └─ Shared repos       │
┌─────────────────────┐       REST / JSON            │                        │
│  Vue.js Web App      │ ────────────────────────── │                        │
└─────────────────────┘       :8080                  └────────┬───────────────┘
                                                              │
                                                     ┌────────┴───────────────┐
                                                     │  PostgreSQL (Hetzner)  │
                                                     └────────────────────────┘
```

## Screenshots

| Welcome | Accounts (gRPC) | Transactions (gRPC) | Debug Panel |
|---------|-----------------|---------------------|-------------|
| Hub screen with server status | Account cards with balances | Filtered list with pagination | Protobuf vs JSON comparison |

## Features

- **Server configuration** — configurable gRPC and REST endpoints with connection testing
- **REST authentication** — login via REST API, JWT token passed to gRPC via metadata
- **gRPC account list** — `AccountService.ListAccounts` with currency badges and balances
- **gRPC transactions** — `TransactionService.ListTransactions` with type filters and pagination
- **gRPC debug panel** — shows RPC method, status code, response time, and protobuf vs JSON payload size comparison

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.41 (Dart) |
| gRPC client | `grpc` + `protobuf` packages |
| Code generation | `protoc` + `protoc-gen-dart` |
| REST client | `http` package (auth only) |
| State | StatefulWidget + ValueNotifier |
| Persistence | SharedPreferences (server config) |

## Project Structure

```
lib/
├── main.dart                    # App entry, routing
├── config/
│   └── server_config.dart       # Server config model + persistence
├── services/
│   ├── auth_service.dart        # REST login, JWT storage
│   ├── grpc_service.dart        # gRPC channel, calls, debug tracking
│   └── grpc_debug.dart          # Debug info model + notifier
├── screens/
│   ├── welcome_screen.dart      # Hub with Sign in + Server config
│   ├── server_config_screen.dart
│   ├── login_screen.dart        # REST auth + demo credentials hint
│   ├── accounts_screen.dart     # gRPC ListAccounts
│   ├── transactions_screen.dart # gRPC ListTransactions + filters
│   └── grpc_debug_sheet.dart    # Bottom sheet with payload comparison
├── generated/                   # protoc-gen-dart output
│   ├── accounts.pb.dart
│   ├── accounts.pbgrpc.dart
│   ├── transactions.pb.dart
│   └── transactions.pbgrpc.dart
└── proto/                       # Source proto files
    ├── accounts.proto
    └── transactions.proto
```

## Getting Started

### Prerequisites

- Flutter SDK 3.41+
- `protoc` (Protocol Buffers compiler)
- `protoc-gen-dart` (`dart pub global activate protoc_plugin`)

### Setup

```bash
# Clone
git clone https://github.com/DigitLock/expense-tracker-mobile-demo.git
cd expense-tracker-mobile-demo

# Install dependencies
flutter pub get

# Regenerate gRPC clients (if proto files change)
protoc --dart_out=grpc:lib/generated \
  -Iproto/ \
  proto/accounts.proto \
  proto/transactions.proto

# Run on iOS Simulator
open -a Simulator
flutter run

# Run on Chrome (with CORS disabled for dev)
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

### Demo Server

| Endpoint | Address |
|----------|---------|
| gRPC (plaintext) | `46.224.29.194:50051` |
| REST API | `46.224.29.194:8081` |
| Web frontend | [demo-expensetracker.digitlock.systems](https://demo-expensetracker.digitlock.systems) |

**Demo credentials:** `demo@example.com` / `Demo123!`

## gRPC Implementation Details

### Authentication Flow

1. REST `POST /api/v1/auth/login` → receives JWT token
2. JWT passed to gRPC via metadata: `authorization: Bearer <token>`
3. Server-side unary interceptor validates token and extracts `user_id` / `family_id`

### Proto Services

```protobuf
service AccountService {
  rpc ListAccounts(ListAccountsRequest) returns (ListAccountsResponse);
}

service TransactionService {
  rpc ListTransactions(ListTransactionsRequest) returns (ListTransactionsResponse);
}
```

### Debug Panel

Every gRPC call is instrumented with:
- **RPC method** — full qualified service/method name
- **Status code** — gRPC status (OK, UNAUTHENTICATED, etc.)
- **Duration** — client-side stopwatch measurement
- **Payload comparison** — `response.writeToBuffer().length` vs `jsonEncode(response.toProto3Json())` size

## Related Projects

- **[Expense Tracker Backend](https://github.com/DigitLock/expense-tracker)** — Go backend with dual REST + gRPC API
- **[Web Frontend](https://demo-expensetracker.digitlock.systems)** — Vue.js SPA communicating via REST

## Roadmap

This demo is part of the Expense Tracker project roadmap:

| Version | Description | Status |
|---------|-------------|--------|
| Stage 6 | gRPC server integration | ✅ Complete |
| **v0.4.0** | **Flutter mobile gRPC client (this repo)** | **✅ Complete** |
| v0.1.0 | MVP Release (QA) | ⏳ Next |
| v0.5.0 | Flutter production app | 📋 Planned |

## License

Private project — portfolio demonstration.