-- Member 01: Teesha Udari - Validate the freelancer profile role
CREATE OR ALTER TRIGGER dbo.trg_Freelancer_ValidateRole
ON dbo.FREELANCER
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Freelancer')
        PRINT 'Error: the user must have the role Freelancer!'
    ELSE
        INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years)
        SELECT UserID, Bio, hourly_rate, experience_years FROM inserted;
END;
GO

-- Validate the client profile role
CREATE OR ALTER TRIGGER dbo.trg_Client_ValidateRole
ON CLIENT
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN [USER] u ON u.UserID = i.UserID
               WHERE u.Role <> 'Client')
        PRINT 'Error: the user must have the role Client!'
    ELSE
        INSERT INTO CLIENT (UserID, organization_name, client_type)
        SELECT UserID, organization_name, client_type FROM inserted;
END;
GO

-- Validate the admin profile role
CREATE OR ALTER TRIGGER dbo.trg_Admin_ValidateRole
ON dbo.ADMIN
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Admin')
        PRINT 'Error: the user must have the role Admin!'
    ELSE
        INSERT INTO ADMIN (UserID, Access_level)
        SELECT UserID, Access_level FROM inserted;
END;
GO

-- Validate the manager profile role
CREATE OR ALTER TRIGGER dbo.trg_Manager_ValidateRole
ON dbo.MANAGER
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Manager')
        PRINT 'Error: the user must have the role Manager!'
    ELSE
        INSERT INTO MANAGER (UserID, Department)
        SELECT UserID, Department FROM inserted;
END;
GO

INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years) VALUES (1, 'Should fail!', 3000, 1);
SELECT * FROM FREELANCER;
INSERT INTO CLIENT (UserID, organization_name, client_type) VALUES (2, 'Should fail!', 'Organization');
SELECT * FROM CLIENT;
INSERT INTO ADMIN (UserID, Access_level) VALUES (5, 'Full');
SELECT * FROM ADMIN;
INSERT INTO MANAGER (UserID, Department) VALUES (8, 'Operations');
SELECT * FROM MANAGER;


--Member 02 : Adithi Arundi - Trigger (Update amountPaid / outstandingAmount when a payment is recorded)
GO
CREATE OR ALTER TRIGGER dbo.trg_UpdatePaymentAmount
ON dbo.PAYMENT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Assignments touched by this statement
    DECLARE @Affected TABLE (assignmentID INT PRIMARY KEY);
    INSERT INTO @Affected
    SELECT assignmentID FROM inserted
    UNION
    SELECT assignmentID FROM deleted;

    -- 1. Reject payments that would push Completed + Pending money above the agreed amount
    IF EXISTS (
        SELECT 1
        FROM dbo.ASSIGNMENT a
        JOIN @Affected x ON x.assignmentID = a.assignmentID
        WHERE (SELECT ISNULL(SUM(p.amount), 0)
               FROM dbo.PAYMENT p
               WHERE p.assignmentID = a.assignmentID
                 AND p.[status] IN ('Completed', 'Pending')) > a.agreedAmount
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50201, 'Payment rejected: total Completed and Pending payments would exceed the assignment''s agreed amount.', 1;
    END;

    -- 2. amountPaid = sum of Completed payments; outstandingAmount = agreedAmount - amountPaid
    UPDATE a
    SET amountPaid = ISNULL(t.TotalPaid, 0),
        outstandingAmount = a.agreedAmount - ISNULL(t.TotalPaid, 0)
    FROM dbo.ASSIGNMENT a
    JOIN @Affected x ON x.assignmentID = a.assignmentID
    OUTER APPLY (SELECT SUM(p.amount) AS TotalPaid
                 FROM dbo.PAYMENT p
                 WHERE p.assignmentID = a.assignmentID
                   AND p.[status] = 'Completed') t;
END;
GO

-- One-time resync: makes ASSIGNMENT match the sample payments loaded in 03
-- (needed because 03 runs before this trigger exists)
UPDATE a
SET amountPaid = ISNULL(p.TotalPaid, 0),
    outstandingAmount = a.agreedAmount - ISNULL(p.TotalPaid, 0)
FROM dbo.ASSIGNMENT a
LEFT JOIN (SELECT assignmentID, SUM(amount) AS TotalPaid
           FROM dbo.PAYMENT WHERE [status] = 'Completed'
           GROUP BY assignmentID) p ON p.assignmentID = a.assignmentID;

--Validate reviews
GO
CREATE OR ALTER TRIGGER dbo.trg_Review_Validate
ON dbo.REVIEW
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.ASSIGNMENT a ON a.assignmentID = i.assignmentID WHERE a.[status] <> 'Completed')

    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50401, 'Reviews can only be written for completed assignments.', 1;
    END;

    IF EXISTS (SELECT 1 FROM inserted i 
               JOIN dbo.ASSIGNMENT a ON a.assignmentID = i.assignmentID
               JOIN dbo.PROPOSAL pr ON pr.proposalID = a.proposalID
               JOIN dbo.PROJECT p ON p.projectID = pr.projectID
               WHERE i.reviewerID <> pr.UserID AND i.reviewerID <> p.clientID)

    BEGIN 
        ROLLBACK TRANSACTION;
        THROW 50402, 'The reviewer must be the freelancer or the client of this assignment.', 1;
    END;
END;
GO

