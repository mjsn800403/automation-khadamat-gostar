#!/bin/bash

# =====================================================
# اسکریپت ساخت ریپو گیت‌هاب برای پروژه OrgFlow
# GitHub Repository Setup Script for OrgFlow
# =====================================================

# رنگ‌ها
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}🚀 OrgFlow — GitHub Repository Setup${NC}"
echo "========================================"

# نام ریپو
REPO_NAME="automation-khadamat-gostar"
REPO_DESCRIPTION="سیستم اتوماسیون سازمانی خدمات گستر | OrgFlow Organizational Automation System"

# مسیر فایل‌های داکیومنت
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo -e "${YELLOW}📌 نام ریپو:${NC} $REPO_NAME"
echo -e "${YELLOW}📌 توضیح:${NC} $REPO_DESCRIPTION"
echo ""

# بررسی نصب بودن gh CLI
if command -v gh &> /dev/null; then
    echo -e "${GREEN}✅ GitHub CLI پیدا شد${NC}"

    # بررسی login بودن
    if gh auth status &> /dev/null; then
        echo -e "${GREEN}✅ وارد GitHub هستی${NC}"
    else
        echo -e "${YELLOW}⚠️  لطفاً اول login کن:${NC}"
        gh auth login
    fi

    echo ""
    echo -e "${BLUE}📦 ساخت ریپو جدید...${NC}"

    # ساخت ریپو
    gh repo create "$REPO_NAME" \
        --description "$REPO_DESCRIPTION" \
        --public \
        --confirm

    echo ""
    echo -e "${BLUE}📂 آماده‌سازی git...${NC}"

    # رفتن به پوشه داکیومنت‌ها
    cd "$SCRIPT_DIR"

    git init
    git add .
    git commit -m "docs: مستندات کامل پروژه OrgFlow — خدمات گستر

- README.md: معرفی، tech stack، quick start، roadmap
- docs/ARCHITECTURE.md: معماری سیستم و نمودارها
- docs/API.md: مرجع کامل REST API
- docs/DEPLOYMENT.md: راهنمای deploy روی سرور
- docs/DATABASE.md: schema دیتابیس و روابط
- docs/CONTRIBUTING.md: قوانین مشارکت و code style
- docs/CHANGELOG.md: تاریخچه و roadmap"

    git branch -M main
    git remote add origin "https://github.com/$(gh api user --jq '.login')/$REPO_NAME.git"
    git push -u origin main

    echo ""
    echo -e "${GREEN}🎉 ریپو با موفقیت ساخته شد!${NC}"
    echo -e "${BLUE}🔗 لینک:${NC} https://github.com/$(gh api user --jq '.login')/$REPO_NAME"

else
    echo -e "${YELLOW}⚠️  GitHub CLI نصب نیست.${NC}"
    echo ""
    echo -e "${BLUE}روش ۱ — نصب GitHub CLI (توصیه‌شده):${NC}"
    echo "  brew install gh"
    echo "  gh auth login"
    echo "  bash github-setup.sh"
    echo ""
    echo -e "${BLUE}روش ۲ — دستی با git:${NC}"
    echo ""
    echo "۱. یه ریپو جدید در https://github.com/new بساز:"
    echo "   - Repository name: $REPO_NAME"
    echo "   - Description: $REPO_DESCRIPTION"
    echo "   - Public یا Private"
    echo ""
    echo "۲. بعد این دستورات رو اجرا کن:"
    echo ""
    echo "   cd \"$SCRIPT_DIR\""
    echo "   git init"
    echo "   git add ."
    echo '   git commit -m "docs: مستندات پروژه OrgFlow"'
    echo "   git branch -M main"
    echo "   git remote add origin https://github.com/YOUR_USERNAME/$REPO_NAME.git"
    echo "   git push -u origin main"
fi
