# معماری سیستم OrgFlow | System Architecture

<div dir="rtl">

> نسخه ۱.۰ | خرداد ۱۴۰۵ — Version 1.0 | June 2026

---

## ۱. اهداف معماری | Design Goals

| هدف | توضیح | Goal | Description |
|-----|-------|------|-------------|
| **ماژولار** | هر فاز یک ماژول مستقل | **Modular** | Each phase is an independent module |
| **سبک** | حداقل dependency، PWA score بالا | **Lightweight** | Minimal deps, high Lighthouse score |
| **Type-safe** | TypeScript end-to-end | **Type-safe** | TypeScript throughout |
| **Real-time** | WebSocket برای push events | **Real-time** | WebSocket for push events |
| **RBAC** | سطوح دسترسی per-module | **RBAC** | Per-module permission levels |

---

## ۲. نمودار معماری کلی | High-Level Architecture

```
┌──────────────────────────────────────────────────────────┐
│                    Next.js PWA (Browser)                  │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐  │
│  │  Email   │  │  Notes   │  │  Board   │  │  Auto   │  │
│  │ Module   │  │ Module   │  │ Module   │  │ Module  │  │
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘  │
│  ┌────────────────────────────────────────────────────┐  │
│  │    Core: Auth | UI System | API Client | Store    │  │
│  └────────────────────────────────────────────────────┘  │
└──────────────────┬──────────────────────┬────────────────┘
                   │ REST /api/v1          │ WebSocket
┌──────────────────▼──────────────────────▼────────────────┐
│                     NestJS API Server                     │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐  │
│  │  Email   │  │  Notes   │  │  Board   │  │  Auto   │  │
│  │ Module   │  │ Module   │  │ Module   │  │ Module  │  │
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘  │
│  ┌────────────────────────────────────────────────────┐  │
│  │    Core: Auth | Users | RBAC | Files | Notifs     │  │
│  └────────────────────────────────────────────────────┘  │
└────────┬─────────────────────────────┬───────────────────┘
         │                             │
   ┌─────▼──────┐              ┌───────▼──────┐
   │ PostgreSQL │              │    Redis 7   │
   │    16      │              │  Cache+Queue │
   └─────┬──────┘              └───────┬──────┘
         │                             │
   ┌─────▼──────┐              ┌───────▼──────┐
   │   MinIO    │              │    BullMQ    │
   │  (Files)   │              │   (Workers)  │
   └────────────┘              └──────────────┘
```

---

## ۳. معماری Frontend | Frontend Architecture

### الگوی Module-Based | Module-Based Pattern

هر feature module دارای ساختار زیر است:

```
modules/[feature]/
├── components/      # React components (UI only)
├── hooks/           # Custom React hooks
├── api.ts           # TanStack Query hooks (server state)
└── store.ts         # Zustand slice (client state)
```

### قانون مهم | Critical Rule

> **ماژول‌ها فقط از `core/` import می‌کنند، نه از یکدیگر.**  
> **Modules only import from `core/`, never from each other.**

اگر دو ماژول به چیزی مشترک نیاز داشتند → باید به `core/` منتقل شود.  
If two modules share something → move it to `core/`.

### جریان داده | Data Flow

```
Component
    ↓ (calls)
TanStack Query Hook (api.ts)
    ↓ (HTTP request via)
api-client.ts (Axios instance)
    ↓
NestJS API
    ↓
Prisma → PostgreSQL
```

### State Management

```
Server State  → TanStack Query  (cache, refetch, mutations)
Client State  → Zustand          (auth token, UI state, drafts)
Real-time     → Socket.io client (WebSocket events)
```

---

## ۴. معماری Backend | Backend Architecture

### ساختار Module در NestJS

```
src/modules/[feature]/
├── [feature].module.ts      # DI container, imports
├── [feature].controller.ts  # HTTP routes, DTOs
├── [feature].service.ts     # Business logic
├── [feature].gateway.ts     # WebSocket (if needed)
├── [feature].processor.ts   # BullMQ worker (if needed)
└── dto/
    ├── create-[feature].dto.ts
    └── update-[feature].dto.ts
```

### جریان درخواست | Request Flow

```
HTTP Request
    ↓
nginx (reverse proxy)
    ↓
NestJS Gateway
    ↓
JWT Guard → RBAC Guard
    ↓
Controller (DTO validation)
    ↓
Service (business logic)
    ↓
Prisma ORM
    ↓
PostgreSQL
```

### Email Processing Pipeline

```
IMAP Server
    ↓ (imapflow listener)
EmailService.processIncoming()
    ↓
BullMQ Queue ("email-process")
    ↓
EmailProcessor.handleProcess()
    ↓
Prisma: save to DB
    ↓
Socket.io: emit 'email:new' to user
    ↓
Browser: real-time notification
```

---

## ۵. Database Design | طراحی دیتابیس

### جداول اصلی | Core Tables

```
Users ──────────────────────────────────────────┐
  id, email, name, role, department             │
  ADMIN | MANAGER | MEMBER                       │
                                                 │
Emails ←── sender (User)                        │
  id, subject, body(HTML)                       │
  threadId(self-ref), isRead, isStarred         │
  isDraft, labels[], attachments[]              │
  recipients ──→ EmailRecipient                 │
                                                 │
Notes ←── author (User)                         │
  id, title, content(TipTap JSON)               │
  isShared, tags[], createdAt/updatedAt         │
                                                 │
Board                                            │
  └── Lists (ordered by position)               │
        └── Cards (ordered by position)         │
              assignees ──→ CardAssignee (User) │
              labels[], dueDate, priority        │
              LOW | MEDIUM | HIGH | URGENT       │
```

### Indexing Strategy

```sql
-- Email full-text search
CREATE INDEX emails_search_idx ON "Email" 
  USING GIN(to_tsvector('simple', subject || ' ' || body));

-- pg_trgm برای like search
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX notes_title_trgm ON "Note" USING GIN(title gin_trgm_ops);

-- Cursor-based pagination  
CREATE INDEX emails_created_at_idx ON "Email"(created_at DESC, id);
```

---

## ۶. WebSocket Events | رویدادهای Real-time

### Server → Client

| Event | Payload | کاربرد |
|-------|---------|--------|
| `email:new` | `{ emailId, subject, senderName }` | ایمیل جدید |
| `email:read` | `{ emailId }` | تغییر وضعیت خواندن |
| `board:card-moved` | `{ cardId, fromListId, toListId, position }` | جابجایی کارت |
| `board:card-updated` | `{ card }` | ویرایش کارت |
| `notification:new` | `{ type, message, link }` | اعلان جدید |

### Client → Server

| Event | Payload | کاربرد |
|-------|---------|--------|
| `board:move-card` | `{ cardId, toListId, position }` | drag & drop |
| `email:mark-read` | `{ emailId }` | mark as read |

---

## ۷. Authentication & Authorization

### JWT Flow

```
POST /api/v1/auth/login
    ↓
AuthService.validateUser() → Passport Local Strategy
    ↓
JwtService.sign({ userId, role, email })
    → accessToken (7d expiry)
    → refreshToken (30d expiry)
    
Subsequent requests:
Authorization: Bearer <accessToken>
    ↓
JwtStrategy.validate()
    ↓
RbacGuard.canActivate()
```

### RBAC Matrix

| Permission | ADMIN | MANAGER | MEMBER |
|------------|-------|---------|--------|
| Email (own) | ✅ | ✅ | ✅ |
| Email (all) | ✅ | ✅ | ❌ |
| Notes (own) | ✅ | ✅ | ✅ |
| Notes (shared) | ✅ | ✅ | ✅ |
| Board (create) | ✅ | ✅ | ❌ |
| Board (member) | ✅ | ✅ | ✅ |
| Users (manage) | ✅ | ❌ | ❌ |
| Automation | ✅ | ✅ | ❌ |

---

## ۸. Performance Considerations

### Pagination
- Email list: **cursor-based** (نه offset) — `after=<lastId>`
- Notes, Cards: cursor-based یا limit/offset بسته به use case

### Caching Strategy
```
Redis Cache Keys:
  user:{id}:profile          TTL: 1h
  board:{id}:full            TTL: 5m
  email:{id}:thread          TTL: 2m

BullMQ Queues:
  email-process              concurrency: 5
  email-send                 concurrency: 10
  notification-send          concurrency: 20
```

### File Storage
- **Attachments**: MinIO (S3-compatible)
- **Access**: Pre-signed URLs (15 min expiry)
- **Direct upload**: Client → MinIO (بدون عبور از API)

---

## ۹. Docker Compose Services

```yaml
services:
  web:      Next.js PWA        port: 3000
  api:      NestJS             port: 3001
  db:       PostgreSQL 16      port: 5432
  redis:    Redis 7 Alpine     port: 6379
  minio:    MinIO              port: 9000 (API), 9001 (Console)
  nginx:    Reverse Proxy      port: 80, 443
```

### Production Volumes
```
pgdata/     — PostgreSQL data
redisdata/  — Redis persistence
miniodata/  — File storage
certs/      — SSL certificates
logs/       — nginx logs + app logs
backups/    — Daily DB dumps
```

---

*آخرین ویرایش: خرداد ۱۴۰۵ | Last updated: June 2026*

</div>
