USE SRMS_DB;
GO


CREATE OR ALTER PROCEDURE sp_ViewGrades_MLS
    @Username VARBINARY(256)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserClearance INT;

    SELECT @UserClearance = ClearanceLevel
    FROM Users
    WHERE Username = @Username;

    -- No Read Up
    IF @UserClearance < 3
    BEGIN
        RAISERROR ('Access Denied: Insufficient Clearance', 16, 1);
        RETURN;
    END

    SELECT
        CAST(DecryptByKey(StudentID) AS NVARCHAR(50)) AS StudentID,
        CourseID,
        CAST(DecryptByKey(GradeValue) AS NVARCHAR(10)) AS Grade
    FROM Grades;
END;
GO



GRANT EXECUTE ON sp_ViewGrades_MLS TO InstructorRole, AdminRole;
GO



CREATE OR ALTER VIEW vw_Students_Confidential
AS
SELECT
    CAST(DecryptByKey(StudentID) AS NVARCHAR(50)) AS StudentID,
    FullName,
    Email,
    Department
FROM Student
WHERE ClearanceLevel <= 2;
GO



CREATE OR ALTER PROCEDURE sp_AddCourse_MLS
    @Username VARBINARY(256),
    @CourseID INT,
    @CourseName NVARCHAR(100),
    @Description NVARCHAR(MAX),
    @PublicInfo NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserClearance INT;
    SELECT @UserClearance = ClearanceLevel
    FROM Users
    WHERE Username = @Username;

    -- No Write Down
    IF @UserClearance > 1
    BEGIN
        RAISERROR ('Write Down Violation', 16, 1);
        RETURN;
    END

    INSERT INTO Course
    VALUES (@CourseID, @CourseName, @Description, @PublicInfo);
END;
GO




