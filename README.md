# فرم‌یار — Telegram Mini App

مینی‌اپ فارسی برای ساخت فرم توسط مدیر و دریافت پاسخ کاربران تلگرام.

## وضعیت
- رابط کاربری: index.html
- دیتابیس Supabase: forms، form_submissions، form_admins
- Edge Function: telegram-forms
- مدیر اولیه از قبل در جدول form_admins ثبت شده است.

## راه‌اندازی نهایی (نیازمند توکن ربات)
توکن ربات را در GitHub یا کد سایت قرار نده.

1. در تلگرام با @BotFather یک ربات بساز و توکن آن را دریافت کن.
2. در Supabase پروژه telegram-forms-miniapp به Edge Functions → Secrets برو و متغیر TELEGRAM_BOT_TOKEN را با مقدار توکن ربات اضافه کن.
3. در GitHub Pages همین مخزن، Settings → Pages را باز کن. Source را روی Deploy from a branch، شاخه main و پوشه /(root) قرار بده.
4. آدرس سایت: https://haghtalabsanan957-commits.github.io
5. در @BotFather دستور /setmenubutton را اجرا کن، ربات را انتخاب کن، عنوان «باز کردن فرم‌ها» بده و URL بالا را ثبت کن.
6. ربات را باز کن و دکمه منو را بزن.

## آدرس‌های پروژه
- Supabase project ref: dkdrklmrayaoftzsjdjy
- Edge Function: https://dkdrklmrayaoftzsjdjy.supabase.co/functions/v1/telegram-forms

## امکانات
- ساخت فرم، توضیحات و فیلدهای متنوع
- فیلد کوتاه، تشریحی، عدد، تلفن، تاریخ، انتخاب تکی/چندگانه و تأیید
- انتشار/غیرفعال‌سازی، ویرایش و حذف فرم
- ثبت پاسخ‌ها، مشاهده پاسخ‌ها و خروجی CSV

## امنیت
اعتبارسنجی Telegram WebApp initData در سمت سرور انجام می‌شود. کلید service-role فقط در Edge Function استفاده می‌شود و در مرورگر قرار نمی‌گیرد. دسترسی ادمین با جدول form_admins کنترل می‌شود.
