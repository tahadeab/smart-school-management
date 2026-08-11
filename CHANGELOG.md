# Changelog

جميع التغييرات المهمة في هذا المشروع موثّقة هنا.

الصيغة مبنية على [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)،
والمشروع يتبع [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-06-XX

### أضيف (Added)
- نظام تسجيل دخول آمن بـ Windows Authentication
- إدارة الطلاب (إضافة / تعديل / حذف / بحث)
- إدارة التسجيل في السنوات الدراسية
- إدارة الرسوم والمدفوعات (مع توليد إيصالات)
- إدارة الدرجات:
  - أعمال السنة (Coursework) والامتحانات (Exam)
  - فصل أول وثاني
  - حساب النتيجة النهائية تلقائياً
- الشهادات الدراسية (ناجح / راسب / تقدير)
- استيراد البيانات من Excel
- تصدير التقارير إلى Excel
- 5 قوالب Excel جاهزة في مجلد Templates
- 3 سكربتات SQL للفحص والضبط
- نسخة احتياطية جاهزة من قاعدة البيانات (458 طالب)

### التقنيات
- .NET Framework 4.7.2
- C# + Windows Forms
- SQL Server (Express أو أعلى)
- ClosedXML 0.97+
- DocumentFormat.OpenXml 2.20+
- Inno Setup 6.7 للمثبّت

### بنية قاعدة البيانات
- `Students` — بيانات الطلاب
- `StudentEnrollments` — التسجيلات لكل سنة دراسية
- `StudentPayments` — المدفوعات
- `StudentSubjectGrades` — الدرجات
- `StudentAcademicCertificates` — الشهادات
- `GradeLevels` — الصفوف الدراسية
- `Subjects` — المواد
- `GradeLevelSubjects` — ربط الصفوف بالمواد
- `AcademicYears` — السنوات الدراسية
- `Users` — مستخدمو النظام
- `SchoolSettings` — إعدادات المدرسة

### الأمان
- كلمات المرور مشفّرة في قاعدة البيانات
- صلاحيات حسب الدور (Role-based)
- Session timeout قابل للضبط

[1.0.0]: #100--2026-06-xx