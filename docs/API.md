# API Reference — OrgFlow

<div dir="rtl">

> Base URL: `http://localhost:3001/api/v1`  
> Interactive Docs (Swagger): `http://localhost:3001/api/docs`

---

## Authentication | احراز هویت

همه endpoint‌ها (جز login/register) نیاز به JWT دارند:

```
Authorization: Bearer <access_token>
```

### POST /auth/login

```json
// Request
{
  "email": "admin@orgflow.ir",
  "password": "admin1234"
}

// Response 200
{
  "accessToken": "eyJhbG...",
  "refreshToken": "eyJhbG...",
  "user": {
    "id": "clx...",
    "name": "مدیر سیستم",
    "email": "admin@orgflow.ir",
    "role": "ADMIN"
  }
}
```

### POST /auth/refresh

```json
// Request
{ "refreshToken": "eyJhbG..." }

// Response 200
{ "accessToken": "eyJhbG..." }
```

### POST /auth/logout

```json
// Response 200
{ "message": "Logged out successfully" }
```

---

## Email Module | ماژول ایمیل

### GET /emails
دریافت صندوق ورودی (paginated)

**Query Parameters:**
| پارامتر | نوع | پیش‌فرض | توضیح |
|---------|-----|---------|-------|
| `after` | string | — | cursor (lastEmailId) |
| `limit` | number | 20 | حداکثر ۵۰ |
| `folder` | string | `inbox` | inbox \| sent \| drafts \| starred \| trash |
| `label` | string | — | فیلتر بر اساس label |

```json
// Response 200
{
  "data": [
    {
      "id": "clx123",
      "subject": "جلسه فردا",
      "sender": { "id": "clx...", "name": "علی احمدی", "email": "ali@orgflow.ir" },
      "isRead": false,
      "isStarred": false,
      "hasAttachment": true,
      "createdAt": "2026-06-06T09:00:00.000Z",
      "preview": "سلام، جلسه فردا ساعت..."
    }
  ],
  "nextCursor": "clx124",
  "hasMore": true
}
```

### GET /emails/:id
دریافت ایمیل + thread کامل

```json
// Response 200
{
  "id": "clx123",
  "subject": "جلسه فردا",
  "body": "<p>سلام...</p>",
  "sender": { "id": "clx...", "name": "علی احمدی", "email": "ali@orgflow.ir" },
  "recipients": [
    { "type": "TO", "user": { "name": "محمد جواد", "email": "mj@orgflow.ir" } }
  ],
  "attachments": [
    { "id": "att1", "name": "report.pdf", "size": 102400, "url": "https://..." }
  ],
  "thread": [
    { "id": "clx120", "subject": "Re: جلسه فردا", "... ": "..." }
  ],
  "createdAt": "2026-06-06T09:00:00.000Z"
}
```

### POST /emails
ارسال ایمیل جدید

```json
// Request
{
  "to": ["ali@orgflow.ir", "sara@orgflow.ir"],
  "cc": [],
  "bcc": [],
  "subject": "گزارش هفتگی",
  "body": "<p>گزارش این هفته...</p>",
  "attachmentIds": ["att1", "att2"],
  "threadId": null  // برای reply: id ایمیل parent
}

// Response 201
{ "id": "clx456", "message": "Email sent successfully" }
```

### POST /emails/draft
ذخیره پیش‌نویس

```json
// Request (same as POST /emails)
// Response 201
{ "id": "clx456", "isDraft": true }
```

### PATCH /emails/:id/read

```json
// Request
{ "isRead": true }
// Response 200
{ "id": "clx123", "isRead": true }
```

### PATCH /emails/:id/star

```json
// Request
{ "isStarred": true }
// Response 200
{ "id": "clx123", "isStarred": true }
```

### DELETE /emails/:id
انتقال به trash (soft delete)

```json
// Response 200
{ "message": "Moved to trash" }
```

### GET /emails/search
جستجوی full-text

**Query:** `?q=گزارش&folder=inbox&from=ali@orgflow.ir`

```json
// Response 200
{
  "data": [ /* same as GET /emails */ ],
  "total": 12
}
```

---

## Notes Module | ماژول یادداشت

### GET /notes

```json
// Response 200
{
  "data": [
    {
      "id": "note1",
      "title": "جلسه هیئت مدیره",
      "isShared": false,
      "tags": ["جلسه", "مهم"],
      "updatedAt": "2026-06-05T14:00:00.000Z",
      "preview": "دستور جلسه: بررسی..."
    }
  ]
}
```

### POST /notes

```json
// Request
{
  "title": "یادداشت جدید",
  "content": { /* TipTap JSON */ },
  "isShared": false,
  "tags": ["کاری"]
}
// Response 201
{ "id": "note2", "title": "یادداشت جدید", "...": "..." }
```

### GET /notes/:id

```json
// Response 200
{
  "id": "note1",
  "title": "جلسه هیئت مدیره",
  "content": {
    "type": "doc",
    "content": [
      { "type": "heading", "attrs": { "level": 1 }, "content": [{ "type": "text", "text": "دستور جلسه" }] },
      { "type": "paragraph", "content": [{ "type": "text", "text": "..." }] }
    ]
  },
  "author": { "name": "محمد جواد" },
  "isShared": false,
  "tags": ["جلسه"],
  "createdAt": "2026-06-01T10:00:00.000Z",
  "updatedAt": "2026-06-05T14:00:00.000Z"
}
```

### PATCH /notes/:id
ذخیره خودکار (autosave)

```json
// Request (partial update)
{
  "title": "عنوان جدید",
  "content": { /* TipTap JSON */ }
}
// Response 200
{ "id": "note1", "updatedAt": "2026-06-06T..." }
```

### DELETE /notes/:id

```json
// Response 200
{ "message": "Note deleted" }
```

---

## Board Module | ماژول بورد

### GET /boards

```json
// Response 200
{
  "data": [
    {
      "id": "board1",
      "title": "پروژه طراحی سایت",
      "cardCount": 12,
      "members": [{ "name": "محمد جواد", "avatar": "..." }]
    }
  ]
}
```

### POST /boards

```json
// Request
{ "title": "بورد جدید", "memberIds": ["user1", "user2"] }
// Response 201
{ "id": "board2", "title": "بورد جدید", "lists": [] }
```

### GET /boards/:id
بورد کامل با تمام lists و cards

```json
// Response 200
{
  "id": "board1",
  "title": "پروژه طراحی سایت",
  "lists": [
    {
      "id": "list1",
      "title": "Todo",
      "position": 0,
      "cards": [
        {
          "id": "card1",
          "title": "طراحی صفحه ورود",
          "description": "...",
          "position": 0,
          "priority": "HIGH",
          "dueDate": "2026-06-15T00:00:00.000Z",
          "assignees": [{ "name": "علی" }],
          "labels": ["UI", "فوری"]
        }
      ]
    },
    { "id": "list2", "title": "In Progress", "position": 1, "cards": [] },
    { "id": "list3", "title": "Done", "position": 2, "cards": [] }
  ]
}
```

### POST /boards/:boardId/lists

```json
// Request
{ "title": "Review", "position": 3 }
// Response 201
{ "id": "list4", "title": "Review", "position": 3 }
```

### POST /cards

```json
// Request
{
  "listId": "list1",
  "title": "تسک جدید",
  "description": "توضیحات...",
  "priority": "MEDIUM",
  "dueDate": "2026-06-20",
  "assigneeIds": ["user1"],
  "labels": ["Backend"]
}
// Response 201
{ "id": "card5", "... ": "..." }
```

### PATCH /cards/:id
ویرایش کارت

```json
// Request (partial)
{ "title": "عنوان جدید", "priority": "URGENT" }
// Response 200
{ "id": "card1", "title": "عنوان جدید", "... ": "..." }
```

### PATCH /cards/:id/move
جابجایی (drag & drop)

```json
// Request
{
  "toListId": "list2",
  "position": 0
}
// Response 200
{ "id": "card1", "listId": "list2", "position": 0 }
```

---

## Files | آپلود فایل

### POST /files/upload
دریافت pre-signed URL برای upload مستقیم به MinIO

```json
// Request
{ "filename": "report.pdf", "contentType": "application/pdf", "size": 102400 }

// Response 201
{
  "uploadUrl": "https://minio.../report.pdf?X-Amz-Signature=...",
  "fileId": "file123",
  "expiresIn": 900  // 15 minutes
}
```

پس از upload → `fileId` را در ایمیل/کارت استفاده کنید.

### GET /files/:id
دریافت download URL

```json
// Response 200
{
  "downloadUrl": "https://minio.../report.pdf?X-Amz-Signature=...",
  "filename": "report.pdf",
  "size": 102400,
  "expiresIn": 900
}
```

---

## Error Responses | پاسخ‌های خطا

```json
// 400 Bad Request
{
  "statusCode": 400,
  "message": ["email must be an email", "password must be longer than 6 characters"],
  "error": "Bad Request"
}

// 401 Unauthorized
{
  "statusCode": 401,
  "message": "Unauthorized"
}

// 403 Forbidden
{
  "statusCode": 403,
  "message": "You don't have permission to access this resource"
}

// 404 Not Found
{
  "statusCode": 404,
  "message": "Email not found"
}

// 500 Internal Server Error
{
  "statusCode": 500,
  "message": "Internal server error"
}
```

---

## Rate Limiting

| Endpoint | Limit |
|----------|-------|
| POST /auth/login | 10 req/min |
| POST /emails (send) | 30 req/min |
| GET /emails/search | 60 req/min |
| سایر | 300 req/min |

---

*برای تست تعاملی: `http://localhost:3001/api/docs` (Swagger UI)*

</div>
