# SmartSchool Management System

نظام إدارة مدرسة متكامل مبني بـ **C# / .NET Framework 4.7.2** مع قاعدة بيانات **SQL Server**.

[![Version](https://img.shields.io/badge/version-v1.0-blue.svg)](CHANGELOG.md)
[![.NET](https://img.shields.io/badge/.NET-4.7.2-purple.svg)](https://dotnet.microsoft.com/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-2019%2B-red.svg)](https://www.microsoft.com/sql-server)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows-lightgrey.svg)](#متطلبات-التشغيل)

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

```powershell
# 1) تحميل المشروع
git clone https://github.com/tahadeab/smart_school.git
cd smart_school

# 2) تثبيت SQL Server Express من
#    https://go.microsoft.com/fwlink/?linkid=2269026

# 3) تثبيت البرنامج (انظر docs/INSTALLATION.md للتفاصيل)
.\scripts\install.ps1

# 4) تشغيل البرنامج
.\SmartSchool\SmartSchool.exe
# أو استخدم الاختصار على سطح المكتب
```

**بيانات الدخول الافتراضية:**
| Username | Password |
|----------|----------|
| `Admin`  | `admin123` |

## متطلبات التشغيل

| المتطلب | الإصدار |
|---------|---------|
| نظام التشغيل | Windows 10 / 11 |
| .NET Framework | 4.7.2 أو أحدث |
| SQL Server | Express / Developer / Standard |
| صلاحيات | Administrator (للتثبيت) |

> 💡 إذا كنت تستخدم SQL Server instance غير افتراضية، عدّل
> Connection String في `SmartSchool.exe.config` بعد التثبيت.
> التفاصيل في [docs/INSTALLATION.md](docs/INSTALLATION.md).

## بنية المشروع

```
SmartSchool/
├── README.md                 ← أنت هنا
├── LICENSE                   ← MIT License
├── CHANGELOG.md              ← سجل التغييرات
├── .gitignore
├── docs/
│   ├── INSTALLATION.md       ← دليل التثبيت المفصّل
│   └── ARCHITECTURE.md       ← (اختياري) شرح بنية النظام
├── scripts/
│   ├── install.ps1           ← سكربت تثبيت آلي
│   ├── restore-database.ps1  ← استعادة قاعدة البيانات
│   └── verify-installation.ps1← فحص ما بعد التثبيت
├── 01_Application/           ← ملفات التطبيق (.exe, .dll, .config)
├── 02_DatabaseBackup/        ← نسخة احتياطية جاهزة من قاعدة البيانات
├── 03_SQLScripts/            ← سكربتات فحص وضبط قاعدة البيانات
└── SetupOutput/              ← المثبّت (Inno Setup) — اختياري
```

## محتويات الحزمة

### `01_Application/`
ملفات تشغيل النظام:
- `SmartSchool.exe` — البرنامج الرئيسي
- `SmartSchool.exe.config` — إعدادات الاتصال
- `*.dll` — المكتبات المطلوبة (ClosedXML, DocumentFormat.OpenXml, RBush, ...)
- `Templates/` — قوالب Excel للتقارير والاستيراد

### `02_DatabaseBackup/`
- `SmartSchoolDatabase_ReadyForSchool.bak` — نسخة احتياطية جاهزة
  - 458 طالب
  - 3573 درجة
  - 458 مدفوعات
  - 139 شهادة دراسية

### `03_SQLScripts/`
- `01_VerifySmartSchoolDatabase.sql` — فحص سلامة البيانات
- `02_SetDatabaseOptions.sql` — ضبط إعدادات الأداء
- `03_CheckSqlServerConnection.sql` — فحص الاتصال بـ SQL Server

### `SetupOutput/`
- `SmartSchool_Setup_v1.0.exe` — مثبّت Inno Setup (اختياري —
  النسخ اليدوي عبر `scripts/install.ps1` أسرع وأوضح).

## التثبيت

التثبيت المفصّل في **[docs/INSTALLATION.md](docs/INSTALLATION.md)**.

ملخص سريع:
1. تأكد من متطلبات التشغيل
2. شغّل `scripts/install.ps1` كـ Administrator
3. أنشئ اختصار على سطح المكتب
4. سجّل دخول بـ `Admin / admin123`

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

## المساهمة

المساهمات مرحّب بها. للبدء:
1. Fork المشروع
2. أنشئ branch للميزة (`git checkout -b feature/AmazingFeature`)
3. Commit تغييراتك (`git commit -m 'Add some AmazingFeature'`)
4. Push إلى الـ branch (`git push origin feature/AmazingFeature`)
5. افتح Pull Request

## الدعم

إذا واجهت مشكلة:
1. راجع [docs/INSTALLATION.md](docs/INSTALLATION.md) — قسم **استكشاف الأخطاء**
2. شغّل `scripts/verify-installation.ps1` للتشخيص
3. افتح Issue على GitHub

## سجل التغييرات

انظر [CHANGELOG.md](CHANGELOG.md) لتفاصيل كل إصدار.

---

**صنع بـ ❤️ لمدارسنا العربية**