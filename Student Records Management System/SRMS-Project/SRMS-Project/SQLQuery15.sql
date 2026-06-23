USE SRMS_DB;
GO

CREATE TABLE Role_Requests (
    RequestID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    RequestedRole NVARCHAR(20) NOT NULL,
    Status NVARCHAR(10) DEFAULT 'Pending',
    RequestDate DATETIME DEFAULT GETDATE()
);
GO




SELECT * FROM Role_Requests;






--الجزء بتاع اضافه طالب عملته هنا لل gui علشان ماعملش فايل جديد


INSERT INTO Users (Username, PasswordHash, Role, ClearanceLevel)
VALUES (
    N'student1',
    HASHBYTES('SHA2_256', CONVERT(VARBINARY(100), N'123')),
    'Student',
    1
);
GO


SELECT Username, Role FROM Users;