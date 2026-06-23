USE SRMS_DB;
GO


OPEN SYMMETRIC KEY SRMS_AES_Key
DECRYPTION BY CERTIFICATE SRMS_Certificate;
GO




CREATE OR ALTER PROCEDURE sp_AddStudent
    @StudentID INT,
    @FullName NVARCHAR(100),
    @Email NVARCHAR(100),
    @Phone NVARCHAR(20),
    @DOB DATE,
    @Department NVARCHAR(50),
    @ClearanceLevel INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Student
    (
        StudentID,
        FullName,
        Email,
        Phone,
        DOB,
        Department,
        ClearanceLevel
    )
    VALUES
    (
        EncryptByKey(Key_GUID('SRMS_AES_Key'), CAST(@StudentID AS NVARCHAR(50))),
        @FullName,
        @Email,
        EncryptByKey(Key_GUID('SRMS_AES_Key'), @Phone),
        @DOB,
        @Department,
        @ClearanceLevel
    );
END;
GO



GRANT EXECUTE ON sp_AddStudent TO AdminRole;
GO



CREATE OR ALTER PROCEDURE sp_ViewStudent
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CAST(DecryptByKey(StudentID) AS NVARCHAR(50)) AS StudentID,
        FullName,
        Email,
        CAST(DecryptByKey(Phone) AS NVARCHAR(20)) AS Phone,
        DOB,
        Department,
        ClearanceLevel
    FROM Student;
END;
GO




GRANT EXECUTE ON sp_ViewStudent TO AdminRole, InstructorRole;
GO



CLOSE SYMMETRIC KEY SRMS_AES_Key;
GO
