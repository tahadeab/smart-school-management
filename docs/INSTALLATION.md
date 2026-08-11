# دليل التثبيت والتشغيل — SmartSchool v1.0

> **ملاحظة هامة:** هذا الدليل يحتوي على الخطوات المختَبرة التي تم تنفيذها
> بالفعل وتشغيل النظام بنجاح. اتبعها بالترتيب.

---

## المحتويات

- [المتطلبات الأساسية](#المتطلبات-الأساسية)
- [التثبيت السريع (سكربت آلي)](#التثبيت-السريع)
- [التثبيت اليدوي المفصّل](#التثبيت-اليدوي)
- [استكشاف الأخطاء](#استكشاف-الأخطاء)
- [ملخص سريع](#ملخص-سريع)

---

## المتطلبات الأساسية

تأكد من توفر التالي على جهازك قبل البدء:

| المتطلب | الإصدار | ملاحظات |
|---------|---------|---------|
| نظام التشغيل | Windows 10 / 11 | مطلوب |
| .NET Framework | 4.7.2 أو أحدث | موجود افتراضياً |
| SQL Server | Express / Developer / Standard | أي نسخة |
| صلاحيات | Administrator | للتثبيت فقط |

### أنواع SQL Server Instance المدعومة

| الـ Instance | Connection String |
|--------------|-------------------|
| Default (`MSSQLSERVER`) | `Server=.` |
| Named (`SQLEXPRESS`) | `Server=.\SQLEXPRESS` |
| Named مخصص | `Server=.\<instance-name>` |

### تحميل SQL Server Express

إذا لم يكن عندك SQL Server، حمّل من:
🔗 [https://go.microsoft.com/fwlink/?linkid=2269026](https://go.microsoft.com/fwlink/?linkid=2269026)

عند التنصيب:
1. اختر **Custom** أو **Basic**
2. **Instance name** خلّه `SQLEXPRESS` (الافتراضي)
3. **Authentication Mode** → اختر **Mixed Mode**
4. استنى دقيقة بعد الانتهاء حتى تكتمل الـ service

---

## التثبيت السريع

### الطريقة الأولى: سكربت آلي

```powershell
# 1) افتح PowerShell كـ Administrator
#    (كليك يمين على Start → Terminal (Admin))

# 2) شغّل سكربت التثبيت
cd "<مسار الحزمة>"
.\scripts\install.ps1
```

السكربت يسألك عن:
- مسار الـ instance (لو غير `SQLEXPRESS`)
- مكان تثبيت البرنامج (الافتراضي `C:\SmartSchool`)

ثم يعمل تلقائياً:
- نسخ الملفات
- تعديل Connection String
- نسخ ملف الـ backup
- استعادة قاعدة البيانات
- إنشاء اختصار سطح المكتب

### الطريقة الثانية: التثبيت اليدوي

إذا واجهت مشكلة في السكربت، اتبع الخطوات اليدوية بالأسفل.

---

## التثبيت اليدوي

### الخطوة 0: فتح PowerShell كـ Administrator

كليك يمين على **Start** ← اختر **Terminal (Admin)** أو **PowerShell (Admin)**.

ستحتاج هذا لتشغيل أوامر SQL.

---

### الخطوة 1: نسخ ملفات البرنامج

سننصب البرنامج في `C:\SmartSchool`.

```powershell
$src = "<مسار الحزمة>\01_Application"
robocopy $src "C:\SmartSchool" /E /R:3 /W:1
```

**مثال:**
```powershell
robocopy "C:\Users\O2\Downloads\Telegram Desktop\SmartSchool_InstallPackeg\SmartSchool_InstallPackeg\01_Application" "C:\SmartSchool" /E /R:3 /W:1
```

> 💡 **لماذا لا نشغّل `SmartSchool_Setup_v1.0.exe`؟**
> المثبّت (Inno Setup) ينسخ نفس الملفات فقط ولا يستعيد قاعدة البيانات
> تلقائياً. النسخ اليدوي عبر `robocopy` أسرع ويعطيك تحكماً كاملاً.

بعد النسخ، تأكد من وجود:
- ✅ `C:\SmartSchool\SmartSchool.exe`
- ✅ `C:\SmartSchool\SmartSchool.exe.config`
- ✅ `C:\SmartSchool\SmartSchool.ico`
- ✅ `C:\SmartSchool\Templates\` (قوالب Excel)

---

### الخطوة 2: تجهيز ملف النسخة الاحتياطية

SQL Server service يعمل بحساب خاص قد لا يستطيع قراءة مجلد `Downloads`، لذا ننقل ملف الـ `.bak` لمكان يستطيع قراءته.

```powershell
New-Item -ItemType Directory -Path "C:\Temp" -Force
Copy-Item -LiteralPath "<مسار الحزمة>\02_DatabaseBackup\SmartSchoolDatabase_ReadyForSchool.bak" `
          -Destination "C:\Temp\SmartSchool_Backup.bak" -Force
```

تأكد أن النسخة تمت (الحجم ~10 MB).

---

### الخطوة 3: تعديل Connection String

افتح `C:\SmartSchool\SmartSchool.exe.config` بأي محرر نصوص (Notepad مثلاً).

ابحث عن السطر:
```xml
connectionString="Server=.\SQLEXPRESS;Database=SmartSchoolDatabase;Trusted_Connection=True;TrustServerCertificate=True;"
```

**عدّله حسب الـ instance عندك:**

#### إذا instance الافتراضية (`MSSQLSERVER`):
```xml
connectionString="Server=.;Database=SmartSchoolDatabase;Trusted_Connection=True;TrustServerCertificate=True;Connect Timeout=5;"
```

#### إذا instance اسمها `SQLEXPRESS`:
```xml
connectionString="Server=.\SQLEXPRESS;Database=SmartSchoolDatabase;Trusted_Connection=True;TrustServerCertificate=True;Connect Timeout=5;"
```

احفظ وأغلق الملف.

---

### الخطوة 4: استعادة قاعدة البيانات

أولاً، اعرف مسار DATA الصحيح لـ instance عندك:

```powershell
$sqlcmd = "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE"
& $sqlcmd -S "." -E -Q "SELECT SERVERPROPERTY('InstanceDefaultDataPath');"
```

غالباً المسار يكون شيئاً مثل:
- `C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\`

ثم شغّل أمر الـ RESTORE:

```powershell
$sqlcmd = "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE"
$bak    = "C:\Temp\SmartSchool_Backup.bak"
$dst    = "<مسار DATA من الخطوة السابقة>"

$restoreSql = @"
USE [master];
ALTER DATABASE [SmartSchoolDatabase] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE [SmartSchoolDatabase]
FROM DISK = N'$bak'
WITH FILE = 1,
MOVE N'SmartSchoolDatabase_ReleaseTest' TO N'${dst}SmartSchoolDatabase.mdf',
MOVE N'SmartSchoolDatabase_ReleaseTest_log' TO N'${dst}SmartSchoolDatabase_log.ldf',
RECOVERY, REPLACE, STATS = 10;
"@

& $sqlcmd -S "." -E -Q $restoreSql
```

في النهاية يجب أن تظهر رسالة:
```
RESTORE DATABASE successfully processed 1050 pages in ...
```

**تحقق من نجاح الاستعادة:**
```powershell
& $sqlcmd -S "." -E -Q "SELECT name, state_desc FROM sys.databases WHERE name = 'SmartSchoolDatabase';"
```
يجب أن يظهر: `SmartSchoolDatabase | ONLINE`

---

### الخطوة 5 (اختياري): تشغيل سكربتات الفحص والضبط

افتح **SQL Server Management Studio (SSMS)** واتصل بـ `.\SQLEXPRESS` أو `.` حسب instance عندك، ثم نفّذ السكربتات من مجلد `03_SQLScripts` بهذا الترتيب:

| # | السكربت | الوظيفة |
|---|---------|---------|
| 1 | `02_SetDatabaseOptions.sql` | ضبط: RECOVERY SIMPLE, AUTO_CLOSE OFF, AUTO_SHRINK OFF, IDENTITY_CACHE OFF |
| 2 | `01_VerifySmartSchoolDatabase.sql` | فحص سلامة البيانات (458 طالب، 3573 درجة، ...) |
| 3 | `03_CheckSqlServerConnection.sql` | فحص الاتصال بـ SQL Server |

> ⚠️ هذه السكربتات **ليست ضرورية لتشغيل النظام**، لكنها تساعد في ضبط الأداء والتحقق من البيانات.
> تم اختبار النظام بنجاح بدونها.

---

### الخطوة 6: إنشاء اختصار على سطح المكتب

```powershell
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut("$env:USERPROFILE\Desktop\SmartSchool.lnk")
$sc.TargetPath = "C:\SmartSchool\SmartSchool.exe"
$sc.WorkingDirectory = "C:\SmartSchool"
$sc.IconLocation = "C:\SmartSchool\SmartSchool.ico"
$sc.Description = "SmartSchool Management System"
$sc.Save()
```

ستظهر أيقونة SmartSchool على سطح المكتب.

---

### الخطوة 7: تشغيل النظام

اضغط مرتين على أيقونة **SmartSchool** من سطح المكتب، أو شغّل:

```
C:\SmartSchool\SmartSchool.exe
```

**بيانات تسجيل الدخول الافتراضية:**
| الحقل | القيمة |
|-------|--------|
| Username | `Admin` |
| Password | `admin123` |

---

### الخطوة 8: تنظيف الملفات المؤقتة

بعد التأكد من عمل النظام، احذف:

```powershell
Remove-Item "C:\Temp\SmartSchool_Backup.bak" -Force
```

> ⚠️ **لا تحذف** ملفات قاعدة البيانات في:
> `C:\Program Files\Microsoft SQL Server\...\DATA\`
> هذه ملفات حيوية للنظام.

---

## استكشاف الأخطاء

### ❌ `Cannot open backup device... Access is denied`
**السبب:** ملف الـ `.bak` في مكان SQL Server لا يستطيع قراءته.
**الحل:** ارجع للخطوة 2 وانسخ إلى `C:\Temp\`.

### ❌ `Login failed for user`
**السبب:** حساب Windows الحالي ليس sysadmin على SQL Server.
**الحل:** في SSMS → Security → Logins → كليك يمين على المستخدم → Properties → Server Roles → فعّل `sysadmin`.

### ❌ `Database 'SmartSchoolDatabase' does not exist`
**السبب:** الاستعادة لم تكتمل.
**الحل:** أعد الخطوة 4.

### ❌ `A network-related or instance-specific error`
**السبب:** Connection String في `SmartSchool.exe.config` غير مطابق للـ instance.
**الحل:** ارجع للخطوة 3.

### ❌ البرنامج يفتح لكن لا يعرض بيانات
**الحل:**
1. تأكد إن Database اسمها `SmartSchoolDatabase` وأنها `ONLINE`
2. شغّل `03_CheckSqlServerConnection.sql` من SSMS
3. تأكد إن Connection String صحيح

### ❌ `SmartSchool.exe` لا يعمل / `missing DLL`
**الحل:**
1. تأكد إن .NET Framework 4.7.2 أو أحدث مثبّت
2. تأكد إنك نسخت **كل** محتويات `01_Application` (مو بس `SmartSchool.exe`)
3. شغّل `verify-installation.ps1` للفحص الشامل

---

## ملخص سريع

```powershell
# 1) Administrator PowerShell
# 2) نسخ الملفات
robocopy "<الحزمة>\01_Application" "C:\SmartSchool" /E /R:3 /W:1

# 3) تجهيز الـ backup
Copy-Item "<الحزمة>\02_DatabaseBackup\SmartSchoolDatabase_ReadyForSchool.bak" `
          "C:\Temp\SmartSchool_Backup.bak" -Force

# 4) تعديل C:\SmartSchool\SmartSchool.exe.config
#    غيّر Server=.\SQLEXPRESS حسب instance عندك

# 5) استعادة DB
& "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE" `
   -S "." -E -Q @"
USE [master];
ALTER DATABASE [SmartSchoolDatabase] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE [SmartSchoolDatabase]
FROM DISK = N'C:\Temp\SmartSchool_Backup.bak'
WITH FILE = 1,
MOVE N'SmartSchoolDatabase_ReleaseTest' TO N'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\SmartSchoolDatabase.mdf',
MOVE N'SmartSchoolDatabase_ReleaseTest_log' TO N'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\SmartSchoolDatabase_log.ldf',
RECOVERY, REPLACE, STATS = 10;
"@

# 6) اختصار سطح المكتب
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut("$env:USERPROFILE\Desktop\SmartSchool.lnk")
$sc.TargetPath = "C:\SmartSchool\SmartSchool.exe"
$sc.Save()

# 7) شغّل SmartSchool.exe وسجّل دخول بـ Admin / admin123
```

---

## أوامر إضافية مفيدة

### معرفة مسار DATA
```powershell
& "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE" `
   -S "." -E -Q "SELECT SERVERPROPERTY('InstanceDefaultDataPath');"
```

### معرفة الـ instances المتاحة
```powershell
Get-Service | Where-Object { $_.Name -match 'MSSQL' } | Format-Table Name, Status
```

### فحص التثبيت
```powershell
.\scripts\verify-installation.ps1
```

---

**انتهى الدليل** — لو واجهت مشكلة، ارجع لقسم [استكشاف الأخطاء](#استكشاف-الأخطاء).