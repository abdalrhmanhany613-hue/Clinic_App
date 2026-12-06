# عيادتي الذكية — Clinic App

نظام حجز مواعيد ذكي للعيادة/المستشفى مبني بـ **Flutter** ومتصل بالكامل بـ **Supabase** (Database + Realtime + Edge Functions).

## المكونات
1. **تطبيق المريض (`lib/main.dart`)**:
   - 16 شاشة متكاملة بالعربي (تسجيل الدخول/التسجيل، التخصصات والأطباء، البحث والفلترة، تفاصيل الطبيب والتقييمات، حجز المواعيد الفعلي، الدفع، إدارة مواعيدي وتعديلها/إلغاؤها، المفضلة، البروفايل، والشات بوت).
   - مربوط مباشرةً بجداول `departments` و `doctors` و `patients` و `appointments` على Supabase.
2. **لوحة تحكم الدكتور (`lib/dashboard_main.dart`)**:
   - متابعة الحجوزات لحظيًا عبر **Supabase Realtime**.
   - تأكيد أو إلغاء الحجوزات مع تحديث فوري في قاعدة البيانات.
3. **الشات بوت الذكي (`supabase/functions/chatbot/index.ts`)**:
   - Supabase Edge Function بتفهم استفسارات المرضى بالعربي والإنجليزي.
   - بتستعلم مباشرة من جداول `departments` و `doctors` و `appointments`.
   - بتفحص المواعيد المتاحة في التاريخ المطلوب وتقترح أقرب 3 بدائل لو المعاد محجوز، مع زر حجز مباشر في التطبيق.

## هيكل المشروع
```text
clinic_app/
├── lib/
│   ├── main.dart               # تطبيق المريض (16 شاشة)
│   ├── dashboard_main.dart     # داشبورد الدكتور (Realtime)
│   └── supabase_config.dart    # إعدادات Supabase
├── supabase/
│   ├── schema.sql              # هيكل قاعدة البيانات والفهارس و RLS
│   └── functions/
│       └── chatbot/
│           └── index.ts        # Edge Function للشات بوت الذكي
├── pubspec.yaml
└── README.md
```

## أوامر التشغيل
```bash
flutter pub get
flutter run -t lib/main.dart -d chrome
flutter run -t lib/dashboard_main.dart -d chrome
```
