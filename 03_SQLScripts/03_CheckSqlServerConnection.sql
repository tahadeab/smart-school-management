USE [master];
GO

PRINT N'========================================';
PRINT N' SmartSchool SQL Server Connection Check';
PRINT N'========================================';
PRINT N'';

------------------------------------------------------------
-- 1) SQL Server instance info
------------------------------------------------------------
PRINT N'1) SQL Server Instance Info';

SELECT
    SERVERPROPERTY('MachineName') AS MachineName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('ServerName') AS ServerName,
    SERVERPROPERTY('Edition') AS SqlEdition,
    SERVERPROPERTY('ProductVersion') AS SqlVersion,
    SERVERPROPERTY('ProductLevel') AS ProductLevel;

PRINT N'';

------------------------------------------------------------
-- 2) Current login info
------------------------------------------------------------
PRINT N'2) Current Login Info';

SELECT
    SUSER_SNAME() AS CurrentSqlLogin,
    SYSTEM_USER AS SystemUser,
    ORIGINAL_LOGIN() AS OriginalLogin;

PRINT N'';

------------------------------------------------------------
-- 3) Check SmartSchoolDatabase exists
------------------------------------------------------------
PRINT N'3) Checking SmartSchoolDatabase';

IF DB_ID(N'SmartSchoolDatabase') IS NULL
BEGIN
    SELECT
        N'FAILED' AS Status,
        N'SmartSchoolDatabase does not exist. Restore the database backup first.' AS Message;

    PRINT N'';
    PRINT N'Available databases:';

    SELECT
        name,
        state_desc,
        recovery_model_desc
    FROM sys.databases
    ORDER BY name;

    RETURN;
END

SELECT
    N'OK' AS Status,
    N'SmartSchoolDatabase exists.' AS Message;

PRINT N'';

------------------------------------------------------------
-- 4) Check database state and access
------------------------------------------------------------
PRINT N'4) Checking Database State And Access';

SELECT
    name,
    state_desc,
    user_access_desc,
    recovery_model_desc,
    is_auto_close_on,
    is_auto_shrink_on
FROM sys.databases
WHERE name = N'SmartSchoolDatabase';

SELECT
    HAS_DBACCESS(N'SmartSchoolDatabase') AS HasDatabaseAccess;

IF HAS_DBACCESS(N'SmartSchoolDatabase') <> 1
BEGIN
    SELECT
        N'FAILED' AS Status,
        N'The current Windows/SQL login does not have access to SmartSchoolDatabase.' AS Message;

    RETURN;
END

PRINT N'';

------------------------------------------------------------
-- 5) Basic read test
------------------------------------------------------------
PRINT N'5) Basic Read Test';

USE [SmartSchoolDatabase];
GO

SELECT
    N'Users' AS TableName,
    COUNT(*) AS RowsCount
FROM Users;

SELECT
    N'AcademicYears' AS TableName,
    COUNT(*) AS RowsCount
FROM AcademicYears;

SELECT
    N'Students' AS TableName,
    COUNT(*) AS RowsCount
FROM Students;

PRINT N'';

------------------------------------------------------------
-- 6) Active academic year
------------------------------------------------------------
PRINT N'6) Active Academic Year';

SELECT
    AcademicYearId,
    Name,
    StartDate,
    EndDate,
    IsActive
FROM AcademicYears
WHERE IsActive = 1;

PRINT N'Expected: exactly one active academic year.';
PRINT N'';

PRINT N'========================================';
PRINT N' Connection Check Finished';
PRINT N'========================================';
GO