-- امسح admin القديم
DELETE FROM Users
WHERE Username = 'admin';
GO

-- ضيف admin جديد بنفس طريقة الهاش بالظبط
INSERT INTO Users (Username, PasswordHash, Role, ClearanceLevel)
VALUES (
    N'admin',
    HASHBYTES('SHA2_256', CONVERT(VARBINARY(100), N'admin123')),
    'Admin',
    4
);
GO

-- اختبار تطابق الهاش
SELECT
    PasswordHash,
    HASHBYTES('SHA2_256', CONVERT(VARBINARY(100), N'admin123')) AS TestHash
FROM Users
WHERE Username = 'admin';
GO

-- اختبار الـ Login
EXEC sp_Login 'admin', 'admin123';
GO
