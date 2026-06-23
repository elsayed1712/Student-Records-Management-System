USE SRMS_DB;
GO

CREATE PROCEDURE sp_Login
    @Username NVARCHAR(50),
    @Password NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PasswordHash VARBINARY(32);

    SET @PasswordHash =
        HASHBYTES('SHA2_256', CONVERT(VARBINARY(100), @Password));

    SELECT
        Role,
        ClearanceLevel
    FROM Users
    WHERE
        Username = @Username
        AND PasswordHash = @PasswordHash;
END;

GO





