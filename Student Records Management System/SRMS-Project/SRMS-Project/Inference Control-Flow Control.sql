USE SRMS_DB;
GO

CREATE OR ALTER PROCEDURE sp_ViewAverageGrade_Inference
    @Username NVARCHAR(50),
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Count INT;
    DECLARE @UserRole NVARCHAR(20);

    SELECT @UserRole = Role
    FROM Users
    WHERE Username = @Username;

    -- Role check
    IF @UserRole NOT IN ('Instructor', 'Admin')
    BEGIN
        RAISERROR ('Access denied.', 16, 1);
        RETURN;
    END

    SELECT @Count = COUNT(*)
    FROM Grades
    WHERE CourseID = @CourseID;

    -- Minimum group size (Inference Control)
    IF @Count < 3
    BEGIN
        RAISERROR ('Inference Control Violation: Group size too small.', 16, 1);
        RETURN;
    END

    OPEN SYMMETRIC KEY SRMS_AES_Key
    DECRYPTION BY CERTIFICATE SRMS_Certificate;

    SELECT
        AVG(
            CAST(
                CAST(DecryptByKey(GradeValue) AS NVARCHAR(50))
                AS FLOAT
            )
        ) AS AvgGrade
    FROM Grades
    WHERE CourseID = @CourseID;

    CLOSE SYMMETRIC KEY SRMS_AES_Key;
END;
GO

GRANT EXECUTE ON sp_ViewAverageGrade_Inference
TO InstructorRole, AdminRole;
GO

-------------------------------------------------------------------

