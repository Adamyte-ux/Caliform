# ملاحظات تنفيذ Supabase

هذه المراجع الرسمية تم الرجوع إليها عند تجهيز ربط Caliform بـSupabase.

## Flutter client

تشرح وثائق Supabase Flutter تهيئة `supabase_flutter` باستخدام رابط المشروع و**publishable key**. هذا المفتاح العام مخصص للاستخدام داخل تطبيق الهاتف، بشرط تقييد الوصول بسياسات Row Level Security. لا تضع أبداً مفتاح `secret` أو `service_role` الإداري داخل التطبيق.

المصدر: https://supabase.com/docs/guides/getting-started/quickstarts/flutter

## تسجيل Google

يدعم Supabase Auth تسجيل الدخول بواسطة Google في Flutter. يحتاج Android إلى OAuth client وبصمة SHA-1 لشهادة التوقيع، وتختلف بصمة debug عن release. يجب أيضاً إعداد Google provider في Supabase Auth وضبط رابط العودة/deep link المناسب لتدفق التطبيق.

المصدر: https://supabase.com/docs/guides/auth/social-login/auth-google

## Row Level Security

عند إتاحة الجداول عبر Data API، يجب تفعيل RLS ومنح الصلاحيات اللازمة فقط لدور `authenticated`، ثم إضافة سياسات لكل عملية تستخدم `auth.uid()` لحصر كل صف بمالكه. لا تعتمد على التطبيق وحده لفرض ملكية البيانات.

المصدر: https://supabase.com/docs/guides/database/postgres/row-level-security

## نطاق قاعدة بيانات Caliform

أنشأ الإعداد الأولي الجدولين `public.caliform_profiles` و`public.caliform_workout_plans` فقط، مع RLS على كليهما. لم تُضف سجلات مستخدمين أو بيانات تجريبية أو جدول اشتراكات. لا يجب قبول استحقاق Pro/Ultra من قيمة يرسلها تطبيق الهاتف؛ تفعيل الاشتراك يحتاج تحققاً موثوقاً على الخادم.
