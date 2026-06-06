# راهنمای مشارکت | Contributing Guide

<div dir="rtl">

---

## قوانین کلی | General Rules

۱. هر feature در یک branch جداگانه توسعه می‌یابد  
۲. قبل از PR، تمام تست‌ها باید pass شوند  
۳. کامنت کدها به فارسی یا انگلیسی (یکدست باشد)  
۴. هر commit پیام واضح داشته باشد (فارسی قابل قبول است)

---

## نامگذاری Branch | Branch Naming

```
feature/email-labels        — ویژگی جدید
fix/board-drag-drop         — رفع باگ
refactor/auth-service       — بازنویسی
docs/api-reference          — مستندات
chore/update-dependencies   — maintenance
```

---

## ساختار Commit | Commit Convention

```
feat: اضافه کردن قابلیت جستجو در ایمیل
fix: رفع باگ drag & drop در board
docs: بروزرسانی API reference
refactor: بهینه‌سازی email processor
test: اضافه کردن unit test برای auth service
chore: بروزرسانی dependencies
```

---

## قانون ماژولار بودن | Modularity Rule

```
✅ import از core/           — مجاز
✅ import از کتابخانه خارجی — مجاز
❌ import از ماژول دیگر     — ممنوع!
```

**مثال درست:**
```typescript
// در modules/email/components/Composer.tsx
import { Button } from '@/core/ui';        // ✅ از core
import { useAuth } from '@/core/auth';     // ✅ از core
import { useEmails } from '../hooks/useEmails'; // ✅ از خودش
```

**مثال غلط:**
```typescript
// در modules/email/
import { Note } from '@/modules/notes/types'; // ❌ از ماژول دیگر
```

اگر دو ماژول به چیز مشترکی نیاز داشتند → آن را به `core/` منتقل کن.

---

## ساختار یک Feature جدید | Adding a New Feature

### Frontend

```bash
# ۱. ایجاد ساختار ماژول
mkdir -p apps/web/modules/[feature]/{components,hooks}
touch apps/web/modules/[feature]/api.ts
touch apps/web/modules/[feature]/store.ts

# ۲. ایجاد page در App Router
mkdir -p apps/web/app/\(dashboard\)/[feature]
touch apps/web/app/\(dashboard\)/[feature]/page.tsx
```

### Backend

```bash
# ۱. ایجاد NestJS module
cd server
nest g module [feature]
nest g controller [feature]
nest g service [feature]

# ۲. ایجاد DTOs
mkdir -p src/modules/[feature]/dto
touch src/modules/[feature]/dto/create-[feature].dto.ts
touch src/modules/[feature]/dto/update-[feature].dto.ts

# ۳. اضافه کردن به Prisma schema
# فایل prisma/schema.prisma را ویرایش کن، سپس:
npx prisma migrate dev --name add-[feature]
```

---

## Code Style

### TypeScript
- از `interface` برای object shapes استفاده کن (نه `type`)
- همه function parameters و return type را annotate کن
- از `any` پرهیز کن — از `unknown` یا generic استفاده کن

### React Components
```tsx
// ✅ Named export (نه default export برای components)
export function EmailList({ emails, onSelect }: EmailListProps) {
  // ...
}

// ✅ Props interface جداگانه
interface EmailListProps {
  emails: Email[];
  onSelect: (id: string) => void;
}
```

### NestJS Services
```typescript
// ✅ Injectable، constructor injection
@Injectable()
export class EmailService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly bullMQ: BullMQService,
  ) {}
}
```

---

## تست | Testing

### Backend (Unit Tests)
```bash
cd server
npm run test              # همه tests
npm run test:watch        # watch mode
npm run test:cov          # با coverage
```

### E2E Tests
```bash
cd server
npm run test:e2e
```

### Frontend (Component Tests)
```bash
cd apps/web
npm run test
```

---

## Pull Request Checklist

قبل از ارسال PR:

- [ ] کد lint بدون خطا است (`npm run lint`)
- [ ] TypeScript بدون خطا است (`npm run type-check`)
- [ ] تست‌ها pass می‌شوند (`npm test`)
- [ ] مستندات در صورت نیاز به‌روز شده
- [ ] نام branch و commit پیام‌ها صحیح است
- [ ] تغییرات breaking change ندارد (یا به درستی مستند شده)

---

## Environment Local Setup

```bash
# clone
git clone https://github.com/YOUR_USERNAME/automation-khadamat-gostar.git
cd automation-khadamat-gostar

# install
npm install && cd server && npm install && cd ../apps/web && npm install && cd ../..

# env
cp .env.example server/.env
# server/.env را پر کن

# docker
cd server && docker-compose up -d

# migration
npx prisma migrate dev --name init && npx prisma db seed

# run
npm run dev  # از root
```

</div>
