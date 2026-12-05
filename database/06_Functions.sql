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
