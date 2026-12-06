-- Member 01: Teesha Udari - Profile summaries
GO
CREATE OR ALTER VIEW vw_UserProfileSummary AS
SELECT
    u.UserID,
    u.Fname,
    u.Lname,
    u.Email,
    u.country,
    u.Role,
    u.Account_Status,
    c.organization_name,
    c.client_type,
    f.hourly_rate,
    f.experience_years,
    a.Access_level,
    m.Department
FROM [USER] u
LEFT JOIN CLIENT c ON c.UserID = u.UserID
LEFT JOIN FREELANCER f ON f.UserID = u.UserID
LEFT JOIN ADMIN a ON a.UserID = u.UserID
LEFT JOIN MANAGER m ON m.UserID = u.UserID;
GO

SELECT * FROM vw_UserProfileSummary;
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Client';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Freelancer';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Admin';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Manager';

--Member 03: Mewni Kulathunga - Proposal Assignment Summary
GO
CREATE OR ALTER VIEW dbo.vw_ProposalAssignmentSummary AS
SELECT
    pr.proposalID,
    pr.projectID,
    p.title AS ProjectTitle,
    p.budget AS ProjectBudget,
    p.status AS ProjectStatus,
    p.clientID,    
    CONCAT(cu.Fname, ' ', cu.Lname) AS ClientName,
    pr.UserID AS FreelancerID,
    CONCAT(fu.Fname, ' ', fu.Lname) AS FreelancerName,
    f.hourly_rate,
    dbo.fn_FreelancerAcceptanceRate(pr.UserID) AS FreelancerAcceptanceRate,
    CAST(
        ISNULL(
            (SELECT SUM(CASE WHEN p2.status = 'Accepted' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0)
             FROM dbo.PROPOSAL p2
             WHERE p2.UserID = pr.UserID), 
        0) AS DECIMAL(5,2)
    ) AS FreelancerAcceptanceRate,
    pr.estimated_days,
    pr.submitted_date,
    pr.status AS ProposalStatus,
    a.assignmentID,
    a.startDate,
    a.endDate,
    a.status AS AssignmentStatus,
    a.agreedAmount,
    a.amountPaid,
    a.outstandingAmount,
    CASE WHEN a.status IN ('Assigned', 'In Progress')
         THEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), a.endDate) 
    END AS DaysRemaining
FROM dbo.PROPOSAL pr
JOIN dbo.PROJECT p ON p.projectID = pr.projectID
JOIN dbo.[USER] cu ON cu.UserID = p.clientID
JOIN dbo.FREELANCER f ON f.UserID = pr.UserID
JOIN dbo.[USER] fu ON fu.UserID = pr.UserID
LEFT JOIN dbo.ASSIGNMENT a ON a.proposalID = pr.proposalID;
GO

SELECT * FROM vw_ProposalAssignmentSummary;

--Member 01: Teesha Udari 
GO
CREATE OR ALTER VIEW dbo.vw_ProjectPaymentSummary AS
SELECT p.projectID, p.title, p.[status] AS ProjectStatus, p.budget,
       CONCAT(u.Fname, ' ', u.Lname) AS ClientName,
       COUNT(a.assignmentID) AS AssignmentCount,
       ISNULL(SUM(CASE WHEN a.[status] <> 'Canceled' THEN a.agreedAmount ELSE 0 END), 0) AS TotalAgreed,
       ISNULL(SUM(a.amountPaid), 0) AS TotalPaid,
       ISNULL(SUM(CASE WHEN a.[status] <> 'Canceled' THEN a.outstandingAmount ELSE 0 END), 0) AS TotalOutstanding
FROM dbo.PROJECT p
JOIN dbo.[USER] u ON u.UserID = p.clientID
LEFT JOIN dbo.PROPOSAL pr ON pr.projectID = p.projectID
LEFT JOIN dbo.ASSIGNMENT a ON a.proposalID = pr.proposalID
GROUP BY p.projectID, p.title, p.[status], p.budget, u.Fname, u.Lname;

-- Member 02: Adithi Arundi
GO
CREATE OR ALTER VIEW dbo.vw_ClientProjectSummary AS
SELECT c.UserID AS ClientID, CONCAT(u.Fname, ' ', u.Lname) AS ClientName, c.client_type, c.organization_name,
       COUNT(p.projectID) AS TotalProjects,
       SUM(CASE WHEN p.[status] = 'Open' THEN 1 ELSE 0 END) AS OpenProjects,
       SUM(CASE WHEN p.[status] = 'In Progress' THEN 1 ELSE 0 END) AS InProgressProjects,
       SUM(CASE WHEN p.[status] = 'Completed' THEN 1 ELSE 0 END) AS CompletedProjects,
       SUM(CASE WHEN p.[status] = 'Canceled' THEN 1 ELSE 0 END) AS CanceledProjects,
       ISNULL(SUM(p.budget), 0) AS TotalBudget,
       dbo.fn_AverageClientRating(c.UserID) AS AverageRating
FROM dbo.CLIENT c
JOIN dbo.[USER] u ON u.UserID = c.UserID
LEFT JOIN dbo.PROJECT p ON p.clientID = c.UserID
GROUP BY c.UserID, u.Fname, u.Lname, c.client_type, c.organization_name;

--Member 03: Mewni Kulathunga
GO
CREATE OR ALTER VIEW dbo.vw_FreelancerPerformance AS
SELECT f.UserID AS FreelancerID, CONCAT(u.Fname, ' ', u.Lname) AS FreelancerName,
       f.hourly_rate, f.experience_years,
       (SELECT COUNT(*) FROM dbo.PROPOSAL pr WHERE pr.UserID = f.UserID) AS ProposalsSubmitted,
       dbo.fn_FreelancerAcceptanceRate(f.UserID) AS AcceptanceRatePercent,
       (SELECT COUNT(*) FROM dbo.ASSIGNMENT a JOIN dbo.PROPOSAL pr ON pr.proposalID = a.proposalID
        WHERE pr.UserID = f.UserID AND a.[status] = 'Completed') AS CompletedAssignments,
       (SELECT ISNULL(SUM(a.amountPaid), 0) FROM dbo.ASSIGNMENT a JOIN dbo.PROPOSAL pr ON pr.proposalID = a.proposalID
        WHERE pr.UserID = f.UserID) AS TotalEarned,
       dbo.fn_AverageFreelancerRating(f.UserID) AS AverageRating
FROM dbo.FREELANCER f
JOIN dbo.[USER] u ON u.UserID = f.UserID;

--Member 04: Chavini Dinisha
GO
CREATE OR ALTER VIEW dbo.vw_RevenueByMonth AS
SELECT YEAR(p.[date]) AS PaymentYear, MONTH(p.[date]) AS PaymentMonth,
       COUNT(*) AS PaymentCount, SUM(p.amount) AS TotalReceived,
       SUM(dbo.fn_CalculatePlatformFee(p.amount, 10.00)) AS PlatformFee
FROM dbo.PAYMENT p
WHERE p.[status] = 'Completed'
GROUP BY YEAR(p.[date]), MONTH(p.[date]);
GO