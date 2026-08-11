USE [SmartSchoolDatabase];
GO

PRINT N'========================================';
PRINT N' SmartSchool Database Verification';
PRINT N'========================================';
PRINT N'';

------------------------------------------------------------
-- 1) Database basic info
------------------------------------------------------------
PRINT N'1) Database Info';

SELECT
    DB_NAME() AS CurrentDatabase,
    SERVERPROPERTY('MachineName') AS MachineName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('Edition') AS SqlEdition,
    SERVERPROPERTY('ProductVersion') AS SqlVersion;

PRINT N'';

------------------------------------------------------------
-- 2) Database options
------------------------------------------------------------
PRINT N'2) Database Options';

SELECT
    name,
    recovery_model_desc,
    is_auto_close_on,
    is_auto_shrink_on,
    compatibility_level
FROM sys.databases
WHERE name = DB_NAME();

SELECT
    name,
    value,
    value_for_secondary
FROM sys.database_scoped_configurations
WHERE name = N'IDENTITY_CACHE';

PRINT N'';

------------------------------------------------------------
-- 3) Academic years
------------------------------------------------------------
PRINT N'3) Academic Years';

SELECT
    AcademicYearId,
    Name,
    StartDate,
    EndDate,
    IsActive,
    DefaultRegistrationFeeAmount
FROM AcademicYears
ORDER BY AcademicYearId;

PRINT N'Expected: 2026-2027 should be the active year.';
PRINT N'';

------------------------------------------------------------
-- 4) Main row counts
------------------------------------------------------------
PRINT N'4) Main Row Counts';

SELECT N'Students' AS TableName, COUNT(*) AS RowsCount FROM Students
UNION ALL
SELECT N'StudentEnrollments', COUNT(*) FROM StudentEnrollments
UNION ALL
SELECT N'StudentPayments', COUNT(*) FROM StudentPayments
UNION ALL
SELECT N'StudentSubjectGrades', COUNT(*) FROM StudentSubjectGrades
UNION ALL
SELECT N'StudentAcademicCertificates', COUNT(*) FROM StudentAcademicCertificates
UNION ALL
SELECT N'GradeLevels', COUNT(*) FROM GradeLevels
UNION ALL
SELECT N'Subjects', COUNT(*) FROM Subjects
UNION ALL
SELECT N'GradeLevelSubjects', COUNT(*) FROM GradeLevelSubjects
UNION ALL
SELECT N'Users', COUNT(*) FROM Users;

PRINT N'Expected important values:';
PRINT N'Students = 458';
PRINT N'StudentEnrollments = 458 if no new-year real enrollments exist yet';
PRINT N'StudentPayments = 458';
PRINT N'StudentSubjectGrades = 3573';
PRINT N'StudentAcademicCertificates = 139';
PRINT N'';

------------------------------------------------------------
-- 5) Enrollments by academic year
------------------------------------------------------------
PRINT N'5) Enrollments By Academic Year';

SELECT
    ay.Name AS AcademicYear,
    COUNT(e.EnrollmentId) AS EnrollmentsCount
FROM AcademicYears ay
LEFT JOIN StudentEnrollments e
    ON e.AcademicYearId = ay.AcademicYearId
GROUP BY ay.Name, ay.AcademicYearId
ORDER BY ay.AcademicYearId;

PRINT N'Expected: 2025-2026 = 458, 2026-2027 = 0 before real registration.';
PRINT N'';

------------------------------------------------------------
-- 6) Final result status for 2025-2026
------------------------------------------------------------
PRINT N'6) Final Result Status For 2025-2026';

SELECT
    e.FinalResultStatus,
    COUNT(*) AS StudentsCount
FROM StudentEnrollments e
INNER JOIN AcademicYears ay
    ON ay.AcademicYearId = e.AcademicYearId
WHERE ay.Name = N'2025-2026'
GROUP BY e.FinalResultStatus
ORDER BY e.FinalResultStatus;

PRINT N'Expected: ناجح = 403, راسب = 55';
PRINT N'';

------------------------------------------------------------
-- 7) Grade distribution for 2025-2026
------------------------------------------------------------
PRINT N'7) Grade Distribution For 2025-2026';

SELECT
    gl.SortOrder,
    gl.Name AS GradeName,
    COUNT(*) AS StudentsCount
FROM StudentEnrollments e
INNER JOIN AcademicYears ay
    ON ay.AcademicYearId = e.AcademicYearId
INNER JOIN GradeLevels gl
    ON gl.GradeLevelId = e.GradeLevelId
WHERE ay.Name = N'2025-2026'
GROUP BY gl.SortOrder, gl.Name
ORDER BY gl.SortOrder;

PRINT N'';

------------------------------------------------------------
-- 8) Payment totals
------------------------------------------------------------
PRINT N'8) Payment Totals';

SELECT
    COUNT(*) AS PaymentsCount,
    SUM(Amount) AS TotalPaid
FROM StudentPayments;

PRINT N'Expected: PaymentsCount = 458, TotalPaid = 4,580,000';
PRINT N'';

------------------------------------------------------------
-- 9) Data integrity checks
------------------------------------------------------------
PRINT N'9) Integrity Checks';

SELECT
    N'Duplicate enrollment for same student/year' AS CheckName,
    COUNT(*) AS ProblemsCount
FROM
(
    SELECT StudentId, AcademicYearId
    FROM StudentEnrollments
    GROUP BY StudentId, AcademicYearId
    HAVING COUNT(*) > 1
) x;

SELECT
    N'2025-2026 enrollments without grades' AS CheckName,
    COUNT(*) AS ProblemsCount
FROM StudentEnrollments e
INNER JOIN AcademicYears ay
    ON ay.AcademicYearId = e.AcademicYearId
WHERE ay.Name = N'2025-2026'
  AND NOT EXISTS
  (
      SELECT 1
      FROM StudentSubjectGrades g
      WHERE g.EnrollmentId = e.EnrollmentId
  );

SELECT
    N'Grades with invalid marks' AS CheckName,
    COUNT(*) AS ProblemsCount
FROM StudentSubjectGrades
WHERE
       (Term1CourseworkMark IS NOT NULL AND (Term1CourseworkMark < 0 OR Term1CourseworkMark > 20))
    OR (Term1ExamMark       IS NOT NULL AND (Term1ExamMark       < 0 OR Term1ExamMark       > 30))
    OR (Term2CourseworkMark IS NOT NULL AND (Term2CourseworkMark < 0 OR Term2CourseworkMark > 20))
    OR (Term2ExamMark       IS NOT NULL AND (Term2ExamMark       < 0 OR Term2ExamMark       > 30));

PRINT N'Expected: all ProblemsCount values should be 0.';
PRINT N'';

------------------------------------------------------------
-- 10) School settings
------------------------------------------------------------
PRINT N'10) School Settings';

SELECT *
FROM SchoolSettings;

PRINT N'';

------------------------------------------------------------
-- 11) Active users
------------------------------------------------------------
PRINT N'11) Users';

SELECT
    UserId,
    Username,
    FullName,
    Role,
    IsActive
FROM Users
ORDER BY UserId;

PRINT N'';

PRINT N'========================================';
PRINT N' Verification Finished';
PRINT N'========================================';
GO