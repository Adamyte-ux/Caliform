# Caliform — تطبيق Flutter

تطبيق كاليستنكس عربي باتجاه RTL وألوان **Chalk & Iron** الدافئة. معرّف Android هو `com.caliform.app`.

## الحالة الحالية

- البريد وكلمة المرور يستخدمان **Supabase Auth**؛ جلسة المستخدم تستمر عبر تخزين Supabase Flutter.
- بيانات الملف الشخصي وخطة التمرين تُحفظ في مشروع Supabase الجديد، وكل مستخدم يقرأ ويعدّل سجلاته فقط عبر سياسات RLS.
- جدول الملف الشخصي هو `public.caliform_profiles`، وجدول الخطط هو `public.caliform_workout_plans`. المشروع يحتوي هذين الجدولين فقط ضمن نطاق Caliform الحالي.
- توجد نسخة محلية مؤقتة للخطة للمزامنة عند تعذّر الشبكة؛ السحابة هي مصدر الحساب والخطة عند توفر الاتصال.
- أزرار Pro وUltra في وضع **التجربة المحلية** فقط. الأسعار المستهدفة هي **Pro — $20/شهر** و**Ultra — $40/شهر**، لكن لا يوجد دفع أو تحقق اشتراك؛ حسابات Supabase الحقيقية تبقى Free.
- الكاميرا لا تحلل الحركة أو الوضعية بعد. لا تعتمد على التطبيق لتقييم السلامة أو منع الإصابة.

## Supabase

المشروع: `Caliform`، المنطقة `eu-central-1`، ومعرّف المشروع `sojlrharmvrthmrofxko`.

رابط المشروع والمفتاح يُمرَّران وقت التشغيل عبر `--dart-define` حتى لا يُحفظ أي API key داخل الكود أو Git. ملف [`lib/supabase_config.dart`](lib/supabase_config.dart) يقرأ `SUPABASE_URL` و`SUPABASE_PUBLISHABLE_KEY` من البيئة فقط. لا تستخدم مفتاح `service_role` أو أي مفتاح إداري داخل تطبيق الهاتف. الوصول للجدولين محكوم بسياسات RLS المرتبطة بـ`auth.uid()`.

تحققت من إعداد Auth: التسجيل بالبريد مفعّل، وتأكيد البريد مطلوب حالياً (`mailer_autoconfirm=false`). بعد إنشاء الحساب، لازم المستخدم يؤكد بريده قبل تسجيل الدخول.

### إعداد القيم المحلية (بدون رفع الأسرار)

انسخ قالب الإعداد المحلي ثم املأ قيمك الحقيقية — هذا الملف مُستبعَد من Git:

```bash
cp dart-define.example.json dart-define.json
# عدّل dart-define.json وضع SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY الحقيقيين
flutter run --dart-define-from-file=dart-define.json
```

أو مرّر القيم مباشرة:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

راجع [`.env.example`](.env.example) لقائمة المتغيرات. إذا شغّلت التطبيق بدون قيم حقيقية، سيبدأ الوضع المحلي/التجريبي لكن تسجيل الدخول الحقيقي لن يعمل حتى تُمرَّر القيم.

## التشغيل والفحص

يتطلب المشروع Flutter stable وDart حسب قيود `pubspec.yaml`. من مجلد المشروع:

```bash
flutter pub get
flutter analyze
flutter run
```

يتضمن Android manifest إذن الإنترنت المطلوب لطلبات Supabase. مع Flutter 3.50، الواجهة تستخدم حزمة Material الرسمية `material_ui`.

## Google OAuth

زر Google في شاشة الدخول يستدعي `signInWithOAuth(OAuthProvider.google)` عبر Supabase Auth مع deep link ‏`com.caliform.app://login-callback/`.

حالة الإعداد الحالية موثقة في [`GOOGLE-OAUTH-SETUP.md`](GOOGLE-OAUTH-SETUP.md): تم إنشاء عميلَي Android وWeb في Google Cloud، وشاشة موافقة OAuth باسم Caliform بحالة `In production`. المتبقي هو تفعيل Google Provider داخل Supabase Dashboard (Web Client ID + Secret هناك فقط) وإضافة redirect ‏`com.caliform.app://login-callback/` ثم اختبار الزر على جهاز حقيقي. لا تُحفظ أسرار OAuth Client داخل هذا المستودع أبداً.

مراجع البداية الرسمية لـSupabase موجودة في [`SUPABASE-IMPLEMENTATION-NOTES.md`](SUPABASE-IMPLEMENTATION-NOTES.md).

## شغلات لاحقة

- إنهاء تفعيل Google Provider في Supabase Dashboard واختبار تسجيل Google على Android.
- إضافة دفع واشتراكات موثّقة على الخادم قبل تفعيل Pro/Ultra للحسابات الحقيقية؛ لا تثق بقيمة tier يرسلها تطبيق الهاتف.
- إضافة تحليل وضعية فعلي واختباره بمراجعة مختصين في السلامة والحركة.

## مراجع رسمية

- [Supabase Flutter quickstart](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [Supabase Google sign-in](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
