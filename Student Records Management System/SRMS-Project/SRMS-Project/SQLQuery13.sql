USE SRMS_DB;
GO

DROP PROCEDURE IF EXISTS sp_Login;
GO




EXEC sp_Login 'admin', 'admin123';



SELECT
    PasswordHash,
    HASHBYTES('SHA2_256', CONVERT(VARBINARY(100), N'admin123')) AS TestHash
FROM Users
WHERE Username = 'admin';
