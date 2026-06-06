# Database Schema — OrgFlow

<div dir="rtl">

> Prisma ORM | PostgreSQL 16  
> فایل schema: `server/prisma/schema.prisma`

---

## نمودار روابط | Entity Relationship Diagram

```
User
 ├──(1:N)── Email (sender)
 ├──(1:N)── EmailRecipient (receiver)
 ├──(1:N)── Note (author)
 ├──(M:N)── Board (member)
 ├──(M:N)── Card (assignee via CardAssignee)
 └──(1:N)── Notification

Email
 ├──(self-ref)── Email (thread/replies)
 ├──(1:N)── EmailRecipient
 ├──(M:N)── Label
 └──(1:N)── Attachment

Board
 └──(1:N)── List
              └──(1:N)── Card
                          ├──(M:N)── User (CardAssignee)
                          └──(M:N)── Label
```

---

## جداول | Tables

### User

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `email` | String | unique |
| `name` | String | نام کامل |
| `avatar` | String? | URL تصویر |
| `role` | Role enum | ADMIN / MANAGER / MEMBER |
| `department` | String? | واحد سازمانی |
| `passwordHash` | String | bcrypt hash |
| `createdAt` | DateTime | auto |

### Email

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `subject` | String | موضوع |
| `body` | String | HTML content |
| `senderId` | String | FK → User |
| `threadId` | String? | FK → Email (self-ref, null = root) |
| `isRead` | Boolean | false |
| `isStarred` | Boolean | false |
| `isDraft` | Boolean | false |
| `createdAt` | DateTime | auto |

### Note

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `title` | String | عنوان |
| `content` | Json | TipTap JSON blocks |
| `authorId` | String | FK → User |
| `isShared` | Boolean | false |
| `tags` | String[] | آرایه tags |
| `createdAt` | DateTime | auto |
| `updatedAt` | DateTime | auto-update |

### Board

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `title` | String | نام بورد |
| `createdAt` | DateTime | auto |

### List

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `title` | String | نام ستون (Todo, In Progress, ...) |
| `position` | Int | ترتیب نمایش |
| `boardId` | String | FK → Board |

### Card

| فیلد | نوع | توضیح |
|------|-----|-------|
| `id` | String (cuid) | PK |
| `title` | String | عنوان تسک |
| `description` | String? | توضیحات (markdown) |
| `position` | Int | ترتیب در list |
| `listId` | String | FK → List |
| `dueDate` | DateTime? | مهلت |
| `priority` | Priority enum | LOW / MEDIUM / HIGH / URGENT |
| `createdAt` | DateTime | auto |

---

## Enums

```prisma
enum Role {
  ADMIN    // دسترسی کامل
  MANAGER  // مدیریت تیم
  MEMBER   // کاربر عادی
}

enum Priority {
  LOW      // کم اهمیت
  MEDIUM   // متوسط (پیش‌فرض)
  HIGH     // مهم
  URGENT   // فوری
}

enum RecipientType {
  TO
  CC
  BCC
}
```

---

## دستورات Prisma | Prisma Commands

```bash
# اجرای migration در development
npx prisma migrate dev --name <migration-name>

# اجرای migration در production
npx prisma migrate deploy

# باز کردن Prisma Studio (GUI)
npx prisma studio

# seed کردن دیتابیس
npx prisma db seed

# Reset کامل دیتابیس (فقط development!)
npx prisma migrate reset

# بروزرسانی Prisma Client بعد از تغییر schema
npx prisma generate
```

---

## Indexes & Performance

```sql
-- Full-text search روی ایمیل
CREATE INDEX email_fts_idx ON "Email" 
  USING GIN(to_tsvector('simple', subject || ' ' || body));

-- جستجوی fuzzy در notes
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX note_title_trgm ON "Note" USING GIN(title gin_trgm_ops);

-- Pagination cursor-based
CREATE INDEX email_cursor_idx ON "Email"("createdAt" DESC, id);
CREATE INDEX note_cursor_idx ON "Note"("updatedAt" DESC, id);

-- Lookup by user
CREATE INDEX email_sender_idx ON "Email"("senderId");
CREATE INDEX note_author_idx ON "Note"("authorId");
CREATE INDEX card_list_position_idx ON "Card"("listId", position);
```

---

## Migrations نامگذاری | Migration Naming Convention

```
init                        — ایجاد اولیه schema
add-email-labels            — اضافه کردن labels به emails
add-card-attachments        — اضافه کردن attachments به cards
update-user-departments     — تغییر user departments
```

</div>
