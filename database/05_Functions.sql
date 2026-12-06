-- Member 03: Mewni Kulathunga - UDF 1
-- Acceptance Rate
GO 
CREATE OR ALTER FUNCTION dbo.fn_FreelancerAcceptanceRate (@FreelancerID INT)
RETURNS DECIMAL(5,2)
AS 
BEGIN
    DECLARE @Decided INT;
    DECLARE @Accepted INT;

    SELECT @Decided = COUNT(*),
           @Accepted = ISNULL(SUM(CASE WHEN status = 'Accepted' THEN 1 ELSE 0 END), 0)
    FROM  dbo.PROPOSAL
    WHERE UserID = @FreelancerID
        AND status IN ('Accepted', 'Rejected');
    
    IF @Decided = 0
        RETURN NULL;

    RETURN CAST(@Accepted * 100.0 / @Decided AS DECIMAL(5,2));
END;
GO


SELECT UserID, dbo.fn_FreelancerAcceptenceRate(UserID) AS AcceptanceRatePercent
FROM FREELANCER;

--Member 04: Chavini Dinisha
--calculate payment totals UDF 01
GO
CREATE OR ALTER FUNCTION dbo.fn_TotalProjectPayments
(
    @ProjectID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);

    SELECT @Total = ISNULL(SUM(p.amount), 0)
    FROM PAYMENT p
    JOIN ASSIGNMENT a ON a.assignmentID = p.assignmentID
    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
    WHERE projectID = @ProjectID
      AND p.[status] = 'Completed';

    RETURN @Total;
END;
GO

 -- Calculate freelancer ratings UDF 02
 go
CREATE OR ALTER FUNCTION dbo.fn_AverageFreelancerRating (@FreelancerID INT)
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @Average DECIMAL(4,2);

    SELECT @Average = AVG(CAST(r.rating AS DECIMAL(4,2)))
    FROM REVIEW R
    JOIN ASSIGNMENT a ON a.assignmentID = r.assignmentID
    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
    JOIN PROJECT p ON p.projectID = pr.projectID
    WHERE pr.UserID = @FreelancerID AND r.reviewerID = p.clientID;

    RETURN ISNULL(@Average, 0);
END;
GO

-- Calculate client ratings UDF 03
CREATE OR ALTER FUNCTION dbo.fn_AverageClientRating (@ClientID INT)
RETURNS DECIMAL (4,2)
AS
BEGIN
    DECLARE @Average DECIMAL(4,2);

    SELECT @Average = AVG(CAST(r.rating AS DECIMAL(4,2)))
    FROM REVIEW r
    JOIN ASSIGNMENT a ON a.assignmentID = r.assignmentID
    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
    JOIN PROJECT p ON p.projectID = pr.projectID
    WHERE p.clientID = @ClientID AND r.reviewerID = pr.UserID;

    RETURN ISNULL(@Average, 0);
END;
GO

--Member 01: Teesha Udari- Platform fee UDF 04
CREATE OR ALTER FUNCTION dbo.fn_CalculatePlatformFee (@Amount DECIMAL(12,2), @FeePercent DECIMAL(5,2))
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN ROUND(@Amount * @FeePercent / 100.0, 2);
END;
GO