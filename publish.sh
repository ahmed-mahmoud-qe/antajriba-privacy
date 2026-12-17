#!/usr/bin/env bash
# ينشر سياسة الخصوصية بعد ما بريد التواصل يتحدد.
# الاستخدام: ./publish.sh privacy@example.com
set -euo pipefail
EMAIL="${1:-}"
if ! printf '%s' "$EMAIL" | grep -Eq '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'; then
  echo "لازم بريد صحيح. مثال: ./publish.sh privacy@antajriba.app" >&2
  exit 1
fi
if ! grep -q 'CONTACT_EMAIL_PLACEHOLDER' index.html; then
  echo "مفيش مكان فاضي في الصفحة — يمكن البريد اتحط قبل كده." >&2
  exit 1
fi
sed -i "s/CONTACT_EMAIL_PLACEHOLDER/${EMAIL}/g" index.html
LEFT=$(grep -c 'CONTACT_EMAIL_PLACEHOLDER' index.html || true)
if [ "$LEFT" != "0" ]; then echo "فاضل $LEFT مكان فاضي" >&2; exit 1; fi
grep -q "mailto:${EMAIL}" index.html || { echo "لينك البريد مش موجود" >&2; exit 1; }
git add -A
git -c user.email=dev@example.com -c user.name="Miqyas Dev" commit -q -m "privacy policy: publish with contact ${EMAIL}"
echo "تم الحفظ محليًا. الباقي:"
echo "  1) اعمل مستودع عام اسمه antajriba-privacy"
echo "  2) ارفع الفرع main عليه"
echo "  3) Settings → Pages → Deploy from a branch → main / (root) → Save"
echo "  4) افتح الرابط من غير تسجيل دخول وتأكد إن الصفحة بتظهر RTL ومفيش مكان فاضي"
