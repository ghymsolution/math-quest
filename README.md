# Math Quest — المرحلة الأولى

تطبيق رياضيات لتلاميذ السنة السادسة أساسي (Flutter، عربي، RTL).

## الإعداد الأول من الهاتف (في المتصفح)
1. أنشئ مستودعاً جديداً على github.com مع تفعيل خيار Add a README.
2. Add file ثم Upload files، وارفع `math_quest.zip` كما هو.
3. Add file ثم Create new file، واكتب الاسم `.github/workflows/unpack.yml` والصق محتوى unpack.yml ثم Commit.
4. أنشئ بنفس الطريقة `.github/workflows/build-apk.yml` والصق محتواه.
5. من Actions اختر Unpack project ثم Run workflow.

## بناء APK
1. Actions ثم Build APK ثم Run workflow.
2. انتظر العلامة الخضراء.
3. افتح التشغيل، ومن Artifacts نزّل `math-quest-apk`.
4. فك الضغط وثبّت `app-release.apk` (اسمح بالتثبيت من هذا المصدر).

## تعديل ملف
افتحه في GitHub، اضغط أيقونة القلم، عدّل ثم Commit. يبدأ البناء تلقائياً.

## إذا فشل البناء
افتح التشغيل الأحمر، ثم الخطوة التي عليها علامة X، وانسخ آخر الأسطر وأرسلها للمساعدة.

## ملاحظات
- مجلد `android/` يولّده GitHub أثناء البناء.
- نسخة الاختبار موقعة بمفتاح تجريبي يتغير، لذا احذف النسخة القديمة قبل تثبيت الجديدة.
- التوقيع الخاص بـ Google Play يُعدّ في المرحلة التاسعة، ولا تُرفع المفاتيح إلى المستودع.
