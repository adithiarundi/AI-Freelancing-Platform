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

--Member 02 : Adithi Arundi - Trigger (Automatically update payment or outstanding amount when a payment is recorded.)

CREATE OR ALTER TRIGGER dbo.trg_UpdatePaymentAmount
ON dbo.PAYMENT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE A
    SET
        amountPaid = ISNULL(
            (
                SELECT SUM(P.amount)
                FROM dbo.PAYMENT AS P
                WHERE P.assignmentID = A.assignmentID
                AND P.status = 'Completed'
            ), 0
        ),
        outstandingAmount = A.agreedAmount - ISNULL(
            (
                SELECT SUM(P.amount)
                FROM dbo.PAYMENT AS P
                WHERE P.assignmentID = A.assignmentID
                AND P.status = 'Completed'
            ), 0
        )
    FROM dbo.ASSIGNMENT AS A
    WHERE A.assignmentID IN
    (
        SELECT assignmentID FROM inserted
        UNION
        SELECT assignmentID FROM deleted
    );
END;

INSERT INTO PAYMENT
(paymentID, assignmentID, amount, status, [date], method)
VALUES
(1, 1, 30000, 'Completed', GETDATE(), 'Bank Transfer'),
(2, 1, 20000, 'Completed', GETDATE(), 'Cash');

SELECT * FROM ASSIGNMENT;
