# راهنمای Deploy | Deployment Guide

<div dir="rtl">

> OrgFlow — Production Deployment

---

## پیش‌نیاز سرور | Server Requirements

| مورد | حداقل | توصیه‌شده |
|------|--------|-----------|
| OS | Ubuntu 22.04 LTS | Ubuntu 22.04 LTS |
| RAM | 2GB | 4GB |
| CPU | 2 core | 4 core |
| Disk | 30GB | 50GB SSD |
| Docker | 24+ | latest |
| پورت باز | 80, 443 | 80, 443 |

---

## مرحله ۱ — آماده‌سازی سرور | Server Preparation

```bash
# SSH به سرور
ssh user@SERVER_IP

# نصب Docker، nginx، UFW firewall
sudo bash scripts/install-server.sh
```

اسکریپت install-server.sh موارد زیر را نصب می‌کند:
- Docker + Docker Compose
- UFW Firewall (open: 22, 80, 443)
- curl, git, unzip

---

## مرحله ۲ — انتقال پروژه | Transfer Project

**گزینه الف — Git (توصیه‌شده):**
```bash
git clone https://github.com/YOUR_USERNAME/automation-khadamat-gostar.git
cd automation-khadamat-gostar
```

**گزینه ب — SCP از مک:**
```bash
scp -r ~/your-local-path/orgflow user@SERVER_IP:~/
```

**گزینه ج — ZIP:**
```bash
# ایجاد zip (بدون node_modules)
zip -r orgflow.zip orgflow \
  --exclude "*/node_modules/*" \
  --exclude "*/.next/*" \
  --exclude "*/dist/*"

# ارسال و extract روی سرور
scp orgflow.zip user@SERVER_IP:~/
ssh user@SERVER_IP "unzip orgflow.zip"
```

---

## مرحله ۳ — تنظیم Environment | Environment Setup

```bash
cd orgflow
cp .env.production.example .env.prod
nano .env.prod
```

**مقادیر اجباری | Required Values:**

```env
# Application
APP_URL=https://YOUR_DOMAIN.ir       # یا http://SERVER_IP
NODE_ENV=production

# Database (رمز قوی انتخاب کنید)
DB_PASS=SuperSecurePassword123!
DATABASE_URL=postgresql://orgflow:${DB_PASS}@db:5432/orgflow

# Redis
REDIS_URL=redis://redis:6379

# JWT (با openssl rand -base64 64 بسازید)
JWT_SECRET=your-64-char-random-string
JWT_REFRESH_SECRET=another-64-char-random-string
JWT_EXPIRES_IN=7d
JWT_REFRESH_EXPIRES_IN=30d

# MinIO
MINIO_ENDPOINT=minio
MINIO_PORT=9000
MINIO_ACCESS_KEY=orgflow-minio
MINIO_SECRET_KEY=SecureMinioPass123!
MINIO_BUCKET=orgflow

# SMTP (ارسال ایمیل)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=company@gmail.com
SMTP_PASS=gmail-app-password

# IMAP (دریافت ایمیل)
IMAP_HOST=imap.gmail.com
IMAP_PORT=993
IMAP_USER=company@gmail.com
IMAP_PASS=gmail-app-password

# Frontend
FRONTEND_URL=https://YOUR_DOMAIN.ir
```

> ⚠️ **هرگز فایل `.env.prod` را به git push نکنید!**  
> `.env.prod` is in `.gitignore` — never commit it.

---

## مرحله ۴ — تنظیم nginx

**اگر دامنه دارید:**
```bash
sed -i 's/YOUR_DOMAIN.ir/your-actual-domain.ir/g' nginx/nginx.conf
```

**اگر فقط IP دارید (بدون SSL):**

در فایل `nginx/nginx.conf` بخش HTTPS را comment کنید و بخش IP-only را فعال کنید.

---

## مرحله ۵ — Deploy

```bash
bash deploy.sh
```

این اسکریپت:
1. `docker compose -f docker-compose.prod.yml pull`
2. `docker compose -f docker-compose.prod.yml build`
3. `docker compose -f docker-compose.prod.yml up -d`
4. `npx prisma migrate deploy`
5. Health check

---

## مرحله ۶ — SSL با Let's Encrypt

```bash
# پس از اینکه HTTP کار کرد:
docker compose -f docker-compose.prod.yml run --rm certbot \
  certbot certonly --webroot -w /var/www/certbot \
  -d YOUR_DOMAIN.ir -d www.YOUR_DOMAIN.ir \
  --email admin@yourcompany.ir \
  --agree-tos --no-eff-email

# Restart nginx برای اعمال SSL
docker compose -f docker-compose.prod.yml restart nginx
```

---

## دستورات روزانه | Daily Commands

```bash
# وضعیت سرویس‌ها
docker compose -f docker-compose.prod.yml ps

# لاگ‌های real-time
docker compose -f docker-compose.prod.yml logs -f api
docker compose -f docker-compose.prod.yml logs -f web
docker compose -f docker-compose.prod.yml logs -f nginx

# Restart یک سرویس
docker compose -f docker-compose.prod.yml restart api

# Update بعد از push کد جدید
git pull && bash deploy.sh

# Backup دستی دیتابیس
docker compose -f docker-compose.prod.yml exec db \
  pg_dump -U orgflow orgflow | gzip > backups/manual_$(date +%Y%m%d).sql.gz

# ورود به shell دیتابیس
docker compose -f docker-compose.prod.yml exec db \
  psql -U orgflow orgflow
```

---

## آدرس‌ها بعد از Deploy | Post-Deploy URLs

| سرویس | آدرس |
|-------|------|
| App | `https://YOUR_DOMAIN.ir` |
| API Docs | `https://YOUR_DOMAIN.ir/api/docs` |
| MinIO Console | از طریق SSH tunnel: `ssh -L 9001:localhost:9001 user@SERVER_IP` |

---

## Checklist امنیتی | Security Checklist

- [ ] رمزهای قوی در `.env.prod`
- [ ] `JWT_SECRET` با `openssl rand -base64 64` ساخته شده
- [ ] Port 5432 (PostgreSQL) بسته به بیرون
- [ ] Port 6379 (Redis) بسته به بیرون
- [ ] SSH فقط با key (غیرفعال کردن password login)
- [ ] UFW Firewall فعال است
- [ ] Backup روزانه فعال است
- [ ] SSL/HTTPS فعال است
- [ ] `server_tokens off` در nginx (پیش‌فرض فعال)
- [ ] `.env.prod` در `.gitignore`

---

## Backup & Recovery

### Backup خودکار روزانه

در `docker-compose.prod.yml` یک cron job تعریف شده که روزانه ساعت ۲ صبح backup می‌گیرد:

```bash
# مسیر backup‌ها روی سرور
orgflow/backups/
├── orgflow_20260606.sql.gz
├── orgflow_20260605.sql.gz
└── ...
```

### Restore

```bash
gunzip -c backups/orgflow_20260606.sql.gz | \
  docker compose -f docker-compose.prod.yml exec -T db \
  psql -U orgflow orgflow
```

</div>
