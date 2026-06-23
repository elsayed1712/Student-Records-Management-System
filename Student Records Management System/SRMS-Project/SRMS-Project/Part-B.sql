USE SRMS_DB;
GO



CREATE TABLE Role_Requests (
    RequestID INT IDENTITY(1,1) PRIMARY KEY,
    Username VARBINARY(256) NOT NULL,
    CurrentRole NVARCHAR(20) NOT NULL,
    RequestedRole NVARCHAR(20) NOT NULL,
    Reason NVARCHAR(255),
    Status NVARCHAR(20) DEFAULT 'Pending',
    RequestDate DATETIME DEFAULT GETDATE()
);
GO



CREATE OR ALTER PROCEDURE sp_SubmitRoleRequest
    @Username VARBINARY(256),
    @RequestedRole NVARCHAR(20),
    @Reason NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentRole NVARCHAR(20);

    SELECT @CurrentRole = Role
    FROM Users
    WHERE Username = @Username;

    INSERT INTO Role_Requests
    (Username, CurrentRole, RequestedRole, Reason)
    VALUES
    (@Username, @CurrentRole, @RequestedRole, @Reason);
END;
GO





GRANT EXECUTE ON sp_SubmitRoleRequest TO StudentRole, TARole;
GO







CREATE OR ALTER PROCEDURE sp_ViewPendingRoleRequests
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        RequestID,
        CAST(DecryptByKey(Username) AS NVARCHAR(50)) AS Username,
        CurrentRole,
        RequestedRole,
        Reason,
        RequestDate,
        Status
    FROM Role_Requests
    WHERE Status = 'Pending';
END;
GO




GRANT EXECUTE ON sp_ViewPendingRoleRequests TO AdminRole;
GO



CREATE OR ALTER PROCEDURE sp_ApproveRoleRequest
    @RequestID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Username VARBINARY(256);
    DECLARE @NewRole NVARCHAR(20);

    SELECT
        @Username = Username,
        @NewRole = RequestedRole
    FROM Role_Requests
    WHERE RequestID = @RequestID;

    UPDATE Users
    SET Role = @NewRole
    WHERE Username = @Username;

    UPDATE Role_Requests
    SET Status = 'Approved'
    WHERE RequestID = @RequestID;
END;
GO





CREATE OR ALTER PROCEDURE sp_DenyRoleRequest
    @RequestID INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Role_Requests
    SET Status = 'Denied'
    WHERE RequestID = @RequestID;
END;
GO




GRANT EXECUTE ON sp_ApproveRoleRequest TO AdminRole;
GRANT EXECUTE ON sp_DenyRoleRequest TO AdminRole;
GO
