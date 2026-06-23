USE SRMS_DB;
GO

CREATE ROLE AdminRole;
CREATE ROLE InstructorRole;
CREATE ROLE TARole;
CREATE ROLE StudentRole;
CREATE ROLE GuestRole;
GO



DENY SELECT, INSERT, UPDATE, DELETE ON Student TO PUBLIC;
DENY SELECT, INSERT, UPDATE, DELETE ON Instructor TO PUBLIC;
DENY SELECT, INSERT, UPDATE, DELETE ON Grades TO PUBLIC;
DENY SELECT, INSERT, UPDATE, DELETE ON Attendance TO PUBLIC;
GO


GRANT SELECT ON Course TO
    GuestRole,
    StudentRole,
    TARole,
    InstructorRole,
    AdminRole;
GO



CREATE OR ALTER PROCEDURE sp_ViewPublicCourses
AS
BEGIN
    SET NOCOUNT ON;

    SELECT CourseID, CourseName, PublicInfo
    FROM Course;
END;
GO


GRANT EXECUTE ON sp_ViewPublicCourses TO
    GuestRole,
    StudentRole,
    TARole,
    InstructorRole,
    AdminRole;
GO


CREATE OR ALTER PROCEDURE sp_Admin_AddUser
    @Username VARBINARY(256),
    @PasswordHash VARBINARY(256),
    @Role NVARCHAR(20),
    @ClearanceLevel INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Users (Username, PasswordHash, Role, ClearanceLevel)
    VALUES (@Username, @PasswordHash, @Role, @ClearanceLevel);
END;
GO
  



 GRANT EXECUTE ON sp_Admin_AddUser TO AdminRole;
GO
