USE SRMS_DB;
GO

/* ======================================================
   Flow Control
   Prevent Downward Flow (Secret data)
====================================================== */

CREATE OR ALTER PROCEDURE sp_InsertAttendance_FlowControl
    @Username NVARCHAR(50),
    @StudentID NVARCHAR(50),
    @CourseID INT,
    @Status BIT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserClearance INT;
    DECLARE @UserRole NVARCHAR(20);

    SELECT 
        @UserClearance = ClearanceLevel,
        @UserRole = Role
    FROM Users
    WHERE Username = @Username;

    -- Role check
    IF @UserRole NOT IN ('Instructor', 'Admin')
    BEGIN
        RAISERROR ('Access denied.', 16, 1);
        RETURN;
    END

    -- Attendance = Secret (3)
    -- Prevent Downward Flow
    IF @UserClearance < 3
    BEGIN
        RAISERROR ('Flow Control Violation: Downward flow detected.', 16, 1);
        RETURN;
    END

    OPEN SYMMETRIC KEY SRMS_AES_Key
    DECRYPTION BY CERTIFICATE SRMS_Certificate;

    INSERT INTO Attendance
    (
        StudentID,
        CourseID,
        Status,
        DateRecorded
    )
    VALUES
    (
        EncryptByKey(Key_GUID('SRMS_AES_Key'), @StudentID),
        @CourseID,
        @Status,
        GETDATE()
    );

    CLOSE SYMMETRIC KEY SRMS_AES_Key;
END;
GO

GRANT EXECUTE ON sp_InsertAttendance_FlowControl
TO InstructorRole, AdminRole;
GO

DENY SELECT ON Attendance TO PUBLIC;
GO