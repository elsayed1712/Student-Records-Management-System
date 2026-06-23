USE SRMS_DB;
GO



OPEN SYMMETRIC KEY SRMS_AES_Key
DECRYPTION BY CERTIFICATE SRMS_Certificate;

INSERT INTO Users (Username, PasswordHash, Role, ClearanceLevel)
VALUES (
    EncryptByKey(Key_GUID('SRMS_AES_Key'), 'admin'),
    EncryptByKey(Key_GUID('SRMS_AES_Key'), 'admin123'),
    'Admin',
    4
);

CLOSE SYMMETRIC KEY SRMS_AES_Key;












OPEN SYMMETRIC KEY SRMS_AES_Key
DECRYPTION BY CERTIFICATE SRMS_Certificate;

SELECT
    CAST(DecryptByKey(Username) AS NVARCHAR(50)) AS Username,
    Role,
    ClearanceLevel
FROM Users;

CLOSE SYMMETRIC KEY SRMS_AES_Key;
