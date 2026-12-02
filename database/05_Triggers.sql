--Member 02 : Trigger (Automatically update payment or outstanding amount when a payment is recorded.)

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
