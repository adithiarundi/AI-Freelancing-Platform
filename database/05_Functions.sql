-- Member 03: Mewni Kulathunga - UDF 1
-- Acceptance Rate
GO 
CREATE OR ALTER FUNCTION dbo.fn_FreelancerAcceptenceRate (@FreelancerID INT)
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
CREATE OR ALTER FUNCTION dbo.fn_AverageFreelancerRating
(
    @FreelancerID INT
)
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @Average DECIMAL(4,2);

    SELECT @Average = ISNULL(
        AVG(CAST(rating AS DECIMAL(4,2))), 0
    )
    FROM REVIEW
    WHERE freelancerID = @FreelancerID;

    RETURN @Average;
END;
GO
