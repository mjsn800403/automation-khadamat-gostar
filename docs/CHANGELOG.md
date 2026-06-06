# Changelog — OrgFlow

<div dir="rtl">

تمام تغییرات مهم پروژه در این فایل ثبت می‌شوند.  
All notable changes to this project are documented here.

فرمت: [Semantic Versioning](https://semver.org/) | [Keep a Changelog](https://keepachangelog.com/)

---

## [Unreleased] — در دست توسعه

### در حال توسعه | In Progress
- فاز ۱: Auth + Email + Notes

---

## [0.1.0] — ۱۴۰۵/۰۳/۱۶ (2026-06-06)

### Added — اضافه شده
- 🏗️ ساختار اولیه پروژه (monorepo: `apps/web` + `server`)
- 📐 System Design Document (`system-design.md`)
- 🐳 Docker Compose (PostgreSQL 16 + Redis 7 + MinIO)
- 🔐 پیکربندی NestJS + Auth Module (JWT + Passport)
- 📦 Next.js 14 App Router scaffold
- 🎨 TailwindCSS + shadcn/ui setup
- 🗄️ Prisma schema (User, Email, Note, Board, List, Card)
- 🚀 Deploy script + nginx config + Production Docker Compose
- 📖 مستندات اولیه (README, DEPLOYMENT)
- ⚙️ `.env.example` و `.env.production.example`
- 🖥️ Mac shortcut scripts (1-setup, 2-start, 3-stop)

### Architecture Decisions
- **Monorepo** با npm workspaces (نه Turborepo) — سادگی اولیه
- **Module-based** frontend — هر feature ایزوله
- **Cursor-based pagination** برای email inbox
- **BullMQ** برای email queue (نه Agenda.js) — type-safe, Redis-native
- **MinIO** برای file storage — S3-compatible، self-hosted

---

## فازهای آینده | Upcoming Phases

### [0.2.0] — فاز ۱ (تخمین: مرداد ۱۴۰۵)
- [ ] Auth: Login / Register / JWT refresh
- [ ] Email: Inbox, Thread view, Composer (TipTap)
- [ ] Email: IMAP listener + BullMQ processor
- [ ] Notes: Block editor (TipTap), List, CRUD
- [ ] RBAC: Guard per module
- [ ] WebSocket: email:new, notification:new
- [ ] PWA: manifest + service worker

### [0.3.0] — فاز ۲ (تخمین: شهریور ۱۴۰۵)
- [ ] Board: Kanban (dnd-kit)
- [ ] Cards: Create, Edit, Move, Assign
- [ ] WebSocket: board:card-moved, board:card-updated
- [ ] Labels: رنگ‌بندی cards

### [0.4.0] — فاز ۳ (تخمین: مهر ۱۴۰۵)
- [ ] Calendar: Shamsi (jalaali-js)
- [ ] Events: Create, Edit, Recurrence
- [ ] یکپارچه‌سازی با Board (due dates)

### [0.5.0] — فاز ۴ (تخمین: آذر ۱۴۰۵)
- [ ] Automation Engine: Rule-based triggers
- [ ] Event Bus: cross-module events
- [ ] Integrations: Email → Board card auto-create
- [ ] Scheduled Jobs: recurring tasks

</div>
