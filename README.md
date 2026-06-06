# OrgFlow — سیستم اتوماسیون سازمانی خدمات گستر
# OrgFlow — Khadamat Gostar Organizational Automation System

<div dir="rtl">

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Node.js](https://img.shields.io/badge/Node.js-20+-green.svg)](https://nodejs.org/)
[![NestJS](https://img.shields.io/badge/NestJS-10-red.svg)](https://nestjs.com/)
[![Next.js](https://img.shields.io/badge/Next.js-14-black.svg)](https://nextjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5-blue.svg)](https://www.typescriptlang.org/)

---

## 📋 فهرست مطالب | Table of Contents

- [معرفی](#معرفی)
- [ویژگی‌ها](#ویژگیها)
- [Tech Stack](#tech-stack)
- [نصب و راه‌اندازی](#نصب-و-راهاندازی)
- [فاز بندی](#فاز-بندی)
- [ساختار پروژه](#ساختار-پروژه)
- [API](#api)
- [Deploy](#deploy)
- [مشارکت](#مشارکت)

---

## معرفی

**OrgFlow** یک پلتفرم اتوماسیون سازمانی مبتنی بر وب (PWA) است که برای شرکت **خدمات گستر** طراحی شده است.  
این سیستم تمام نیازهای ارتباطی و مدیریتی سازمان را در یک پلتفرم یکپارچه گرد هم می‌آورد.

**OrgFlow** is a web-based (PWA) organizational automation platform designed for **Khadamat Gostar** company, unifying all communication and management needs in one integrated platform.

---

## ✨ ویژگی‌ها | Features

| ماژول | توضیح | Module | Description |
|-------|-------|--------|-------------|
| 📧 **ایمیل سازمانی** | ارسال، دریافت، موضوع‌بندی | **Email** | Send, receive, thread management |
| 📝 **یادداشت‌ها** | ویرایشگر بلوک محور، اشتراک‌گذاری | **Notes** | Block editor, sharing |
| 📋 **بورد کانبان** | مدیریت وظایف با drag & drop | **Board** | Task management with drag & drop |
| 📅 **تقویم شمسی** | برنامه‌ریزی با تقویم جلالی | **Calendar** | Scheduling with Jalali calendar |
| ⚡ **اتومیشن** | قوانین خودکار، Event-based | **Automation** | Rule engine, event-based |
| 🔔 **اعلان‌های Real-time** | WebSocket push notifications | **Notifications** | WebSocket push |
| 🔐 **RBAC** | سطوح دسترسی per-module | **RBAC** | Per-module permissions |

---

## 🛠 Tech Stack

### Frontend
| ابزار | نسخه | کاربرد |
|-------|------|--------|
| Next.js | 14 | App Router, SSR, PWA |
| TypeScript | 5 | Type safety |
| TailwindCSS | 3 | Styling |
| shadcn/ui | latest | Component library (Radix-based) |
| TanStack Query | v5 | Server state, caching |
| Zustand | 4 | Client state (auth, UI) |
| TipTap | 2 | Rich text editor |
| dnd-kit | 6 | Drag & drop (board) |
| date-fns + jalaali-js | latest | Date handling + Shamsi calendar |
| Socket.io-client | 4 | Real-time |
| next-pwa | latest | PWA manifest + service worker |

### Backend
| ابزار | نسخه | کاربرد |
|-------|------|--------|
| NestJS | 10 | Modular API framework |
| Prisma ORM | 5 | DB access, migrations |
| PostgreSQL | 16 | Primary database |
| Redis | 7 | Cache + BullMQ queue |
| Socket.io | 4 | WebSocket server |
| BullMQ | 4 | Email queue, async jobs |
| Nodemailer | 6 | SMTP send |
| imapflow | 1 | IMAP receive |
| MinIO | latest | S3-compatible file storage |
| Passport.js + JWT | latest | Authentication |

### Infrastructure
| ابزار | کاربرد |
|-------|--------|
| Docker Compose | Local + Production |
| nginx | Reverse proxy + SSL |

---

## 🚀 نصب و راه‌اندازی | Quick Start

### پیش‌نیازها | Prerequisites

```
Node.js 20+
Docker Desktop
npm 10+
```

### ۱. Clone و نصب | Clone & Install

```bash
git clone https://github.com/YOUR_USERNAME/automation-khadamat-gostar.git
cd automation-khadamat-gostar

# نصب dependencies
npm install
cd server && npm install && cd ..
cd apps/web && npm install && cd ../..
```

### ۲. تنظیم Environment

```bash
cp .env.example server/.env
# فایل server/.env را با مقادیر واقعی پر کنید
```

متغیرهای اصلی | Key Variables:
```env
DATABASE_URL="postgresql://postgres:pass@localhost:5432/orgflow"
REDIS_URL="redis://localhost:6379"
JWT_SECRET="your-secret-key"
SMTP_HOST="smtp.gmail.com"
SMTP_USER="your@email.com"
IMAP_HOST="imap.gmail.com"
```

### ۳. راه‌اندازی دیتابیس | Database Setup

```bash
cd server
docker-compose up -d          # PostgreSQL + Redis + MinIO
npx prisma migrate dev --name init
npx prisma db seed            # ایجاد کاربر admin
```

### ۴. اجرا | Run

```bash
# از ریشه پروژه
npm run dev
```

یا با دستورات مجزا:
```bash
# Terminal 1 — Backend
cd server && npm run dev

# Terminal 2 — Frontend  
cd apps/web && npm run dev
```

### آدرس‌ها | URLs

| سرویس | آدرس |
|-------|------|
| Frontend (PWA) | http://localhost:3000 |
| Backend API | http://localhost:3001 |
| Swagger Docs | http://localhost:3001/api/docs |
| MinIO Console | http://localhost:9001 |

### اطلاعات ورود نمونه | Demo Credentials

| کاربر | ایمیل | رمز |
|-------|-------|-----|
| مدیر سیستم | admin@orgflow.ir | admin1234 |
| کاربر نمونه | user@orgflow.ir | user1234 |

---

## 📅 فاز بندی | Roadmap

| فاز | ماژول‌ها | مدت | وضعیت |
|-----|---------|------|--------|
| **۱** | Auth + Email + Notes | ۶-۸ هفته | 🚧 در حال توسعه |
| **۲** | Board (Kanban) | ۳-۴ هفته | ⏳ بعدی |
| **۳** | Calendar (Shamsi) | ۲-۳ هفته | ⏳ |
| **۴** | Automation Engine | ۴-۶ هفته | ⏳ |

---

## 📁 ساختار پروژه | Project Structure

```
orgflow/
├── apps/
│   └── web/                    # Next.js 14 PWA (Frontend)
│       ├── app/                # App Router pages
│       │   ├── (auth)/         # Login, Register
│       │   └── (dashboard)/    # Protected routes
│       │       ├── email/
│       │       ├── notes/
│       │       ├── board/
│       │       ├── calendar/
│       │       └── automation/
│       ├── modules/            # Feature modules
│       │   ├── email/
│       │   ├── notes/
│       │   ├── board/
│       │   ├── calendar/
│       │   └── automation/
│       └── core/               # Shared core
│           ├── auth/
│           ├── ui/
│           ├── socket/
│           └── api-client.ts
│
└── server/                     # NestJS API (Backend)
    ├── src/
    │   ├── modules/
    │   │   ├── email/
    │   │   ├── notes/
    │   │   ├── board/
    │   │   ├── calendar/
    │   │   └── automation/
    │   └── core/
    │       ├── auth/
    │       ├── users/
    │       ├── files/
    │       └── notifications/
    └── prisma/
        ├── schema.prisma
        └── migrations/
```

---

## 📖 مستندات بیشتر | More Documentation

- [📐 معماری سیستم (System Architecture)](./docs/ARCHITECTURE.md)
- [🔌 API Reference](./docs/API.md)
- [🚀 راهنمای Deploy](./docs/DEPLOYMENT.md)
- [🤝 راهنمای مشارکت (Contributing)](./docs/CONTRIBUTING.md)
- [📋 تغییرات (Changelog)](./docs/CHANGELOG.md)

---

## 📄 License

MIT © خدمات گستر | Khadamat Gostar

</div>
