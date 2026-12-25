# SmartSchool Management System

نظام إدارة مدرسة متكامل لإدارة الطلاب والتسجيل والمدفوعات والدرجات والشهادات، مبني بـ **C# / .NET Framework 4.7.2** مع قاعدة بيانات **SQL Server**. هذا المستودع يوزّع **النسخة الجاهزة للتشغيل** من التطبيق (ملفات تنفيذية + مثبّت + نسخة احتياطية من قاعدة البيانات + سكربتات SQL + التوثيق).

[![Version](https://img.shields.io/badge/version-v1.0.0-blue.svg)](CHANGELOG.md)
[![Release](https://img.shields.io/github/v/release/tahadeab/smart-school-management?style=flat&logo=github)](https://github.com/tahadeab/smart-school-management/releases/latest)
[![.NET](https://img.shields.io/badge/.NET-4.7.2-purple.svg)](https://dotnet.microsoft.com/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-2019%2B-red.svg)](https://www.microsoft.com/sql-server)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows-lightgrey.svg)](#متطلبات-التشغيل)

> **ملاحظة:** الشيفرة المصدرية (C#) غير مضمّنة في هذا المستودع حالياً؛ الموجود هو حزمة التوزيع الجاهزة للتشغيل. المصدر موجود في `01_Application/*.dll` و `SmartSchool.exe` كملفات مُجمّعة فقط.

## نظرة عامة

SmartSchool هو نظام متكامل لإدارة بيانات الطلاب يشمل:
- **إدارة التسجيل** للسنوات الدراسية
- **إدارة المدفوعات** والرسوم الدراسية
- **إدارة الدرجات** (أعمال السنة + الامتحانات)
- **الشهادات الدراسية** (ناجح / راسب / تقديرات)
- **تقارير نهائية** لكل صف وسنة دراسية
- **استيراد وتصدير** قوالب Excel
- **إدارة المستخدمين** بصلاحيات

## بداية سريعة (Quick Start)

الأسهل هو تحميل المثبّت من [صفحة الإصدارات](https://github.com/tahadeab/smart-school-management/releases/latest) وتشغيل `SmartSchool_Setup_v1.0.exe`، أو استخدام سكربت التثبيت من نسخة المستودع:

```powershell
# 1) تحميل المستودع
git clone https://github.com/tahadeab/smart-school-management.git
cd smart-school-management

# 2) تثبيت SQL Server Express (إن لم يكن مثبتاً)
#    https://go.microsoft.com/fwlink/?linkid=2269026

# 3) تثبيت البرنامج من مجلد 01_Application
#    (انظر docs/INSTALLATION.md للتفاصيل)
.\scripts\install.ps1

# 4) تشغيل البرنامج
.\01_Application\SmartSchool.exe
# أو استخدم الاختصار على سطح المكتب
```

**بيانات الدخول الافتراضية:**

| Username | Password |
|----------|----------|
| `Admin`  | `admin123` |

> غيّر كلمة المرور الافتراضية فوراً بعد أول تشغيل.

## متطلبات التشغيل

| المتطلب | الإصدار |
|---------|---------|
| نظام التشغيل | Windows 10 / 11 |
| .NET Framework | 4.7.2 أو أحدث |
| SQL Server | Express / Developer / Standard |
| صلاحيات | Administrator (للتثبيت) |

> إذا كنت تستخدم SQL Server instance غير افتراضية، عدّل Connection String في
> `01_Application/SmartSchool.exe.config` بعد التثبيت (أو `SmartSchool.exe.config` بعد التثبيت).
> التفاصيل في [docs/INSTALLATION.md](docs/INSTALLATION.md).

## بنية المستودع

```text
smart-school-management/
├── README.md                 ← أنت هنا
├── LICENSE                   ← MIT License
├── CHANGELOG.md              ← سجل التغييرات
├── SECURITY.md               ← سياسة الإبلاغ عن الثغرات
├── docs/
│   └── INSTALLATION.md       ← دليل التثبيت المفصّل
├── scripts/
│   ├── install.ps1           ← سكربت تثبيت آلي
│   ├── restore-database.ps1  ← استعادة قاعدة البيانات
│   └── verify-installation.ps1 ← فحص ما بعد التثبيت
├── 01_Application/           ← ملفات التطبيق (.exe, .dll, .config) + Templates/
├── 02_DatabaseBackup/        ← نسخة احتياطية جاهزة من قاعدة البيانات (.bak)
├── 03_SQLScripts/            ← سكربتات فحص وضبط قاعدة البيانات
└── SetupOutput/              ← المثبّت (Inno Setup)
```

## محتويات الحزمة

### `01_Application/`

ملفات تشغيل النظام:

- `SmartSchool.exe` — البرنامج الرئيسي
- `SmartSchool.exe.config` — إعدادات الاتصال
- `*.dll` — المكتبات المطلوبة (ClosedXML, DocumentFormat.OpenXml, RBush, ...)
- `Templates/` — قوالب Excel للتقارير والاستيراد

### `02_DatabaseBackup/`

- `SmartSchoolDatabase_ReadyForSchool.bak` — نسخة احتياطية جاهزة من قاعدة البيانات:

  - 458 طالب
  - 3573 درجة
  - 458 مدفوعات
  - 139 شهادة دراسية

### `03_SQLScripts/`

- `01_VerifySmartSchoolDatabase.sql` — فحص سلامة البيانات
- `02_SetDatabaseOptions.sql` — ضبط إعدادات الأداء
- `03_CheckSqlServerConnection.sql` — فحص الاتصال بـ SQL Server

### `SetupOutput/`

- `SmartSchool_Setup_v1.0.exe` — مثبّت Inno Setup (مرفق أيضاً في صفحة الإصدارات).

## التثبيت

التثبيت المفصّل في **[docs/INSTALLATION.md](docs/INSTALLATION.md)**.

ملخص سريع:

1. تأكد من متطلبات التشغيل
2. شغّل `scripts/install.ps1` كـ Administrator (أو المثبّت من الإصدارات)
3. أنشئ اختصاراً على سطح المكتب
4. سجّل الدخول بـ `Admin / admin123`

## التقنيات المستخدمة

| التقنية | الاستخدام |
|---------|-----------|
| **C# / .NET Framework 4.7.2** | منطق التطبيق |
| **Windows Forms** | واجهة المستخدم |
| **SQL Server** | قاعدة البيانات |
| **ClosedXML** | توليد ملفات Excel |
| **DocumentFormat.OpenXml** | معالجة مستندات Word/Excel |
| **RBush** | فهرسة مكانية |
| **Inno Setup 6.7** | المثبّت |

## الترخيص

هذا المشروع مرخّص تحت [MIT License](LICENSE).

## الدعم

إذا واجهت مشكلة:

1. راجع [docs/INSTALLATION.md](docs/INSTALLATION.md) — قسم **استكشاف الأخطاء**
2. شغّل `scripts/verify-installation.ps1` للتشخيص
3. افتح Issue على GitHub

## سجل التغييرات

انظر [CHANGELOG.md](CHANGELOG.md) لتفاصيل كل إصدار.

---

**صنع بـ ❤️ لمدارسنا العربية**
