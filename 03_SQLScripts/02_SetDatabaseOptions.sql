USE [master];
GO

PRINT N'========================================';
PRINT N' SmartSchool Database Options Setup';
PRINT N'========================================';
PRINT N'';

------------------------------------------------------------
-- 1) Check database exists
------------------------------------------------------------
IF DB_ID(N'SmartSchoolDatabase') IS NULL
BEGIN
    RAISERROR(N'Database SmartSchoolDatabase does not exist. Restore the database first.', 16, 1);
    RETURN;
END
GO

------------------------------------------------------------
-- 2) Set recommended database options
------------------------------------------------------------
PRINT N'1) Setting RECOVERY SIMPLE...';

ALTER DATABASE [SmartSchoolDatabase]
SET RECOVERY SIMPLE;
GO

PRINT N'2) Setting AUTO_CLOSE OFF...';

ALTER DATABASE [SmartSchoolDatabase]
SET AUTO_CLOSE OFF;
GO

PRINT N'3) Setting AUTO_SHRINK OFF...';

ALTER DATABASE [SmartSchoolDatabase]
SET AUTO_SHRINK OFF;
GO

------------------------------------------------------------
-- 3) Set IDENTITY_CACHE OFF
------------------------------------------------------------
PRINT N'4) Setting IDENTITY_CACHE OFF...';

USE [SmartSchoolDatabase];
GO

ALTER DATABASE SCOPED CONFIGURATION SET IDENTITY_CACHE = OFF;
GO

------------------------------------------------------------
-- 4) Verify options
------------------------------------------------------------
USE [master];
GO

PRINT N'5) Verifying database options...';

SELECT
    name,
    recovery_model_desc,
    is_auto_close_on,
    is_auto_shrink_on,
    compatibility_level
FROM sys.databases
WHERE name = N'SmartSchoolDatabase';

USE [SmartSchoolDatabase];
GO

SELECT
    name,
    value,
    value_for_secondary
FROM sys.database_scoped_configurations
WHERE name = N'IDENTITY_CACHE';

PRINT N'';
PRINT N'========================================';
PRINT N' Database Options Setup Finished';
PRINT N'========================================';
GO