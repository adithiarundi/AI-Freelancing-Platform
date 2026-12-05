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
    p.title        AS ProjectTitle,
    p.budget       AS ProjectBudget,
    p.status       AS ProjectStatus,
    p.clientID,    
    CONCAT(cu.Fname, '', cu.Lname)   AS ClientName,
    pr.UserID         AS FreelancerID,
    CONCAT(fu.Fname, '', fu.Lname)   AS FreelancerName,
    p.title             AS ProjectTitle,
    p.budget            AS ProjectBudget,
    p.status            AS ProjectStatus,
    p.clientID,
    CONCAT(cu.Fname, ' ', cu.Lname) AS ClientName,
    pr.UserID           AS FreelancerID,
    CONCAT(fu.Fname, ' ', fu.Lname) AS FreelancerName,

    f.hourly_rate,
    dbo.fn_FreelancerAcceptanceRate(pr.UserID) AS FreelancerAcceptanceRate,
    pr.estimated_days,
    pr.submitted_date,
    pr.status           AS ProposalStatus,
    a.assignmentID,
    a.startDate,
    a.endDate,
    a.status            AS AssignmentStatus,
    a.agreedAmount,
    a.amountPaid,
    a.outstandingAmount,
    CASE WHEN a.status IN ('Assigned', 'In Progress')
         THEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), a.endDate) 
    END AS DaysRemaining
FROM dbo.PROPOSAL pr
JOIN dbo.PROJECT p       ON p.projectID = pr.projectID
JOIN dbo.[USER] cu       ON cu.UserID = p.clientID
JOIN dbo.FREELANCER f    ON f.UserID = pr.UserID
JOIN dbo.[USER] fu       ON fu.UserID = pr.UserID
LEFT JOIN dbo.ASSIGNMENT a ON a.proposalID = pr.proposalID;
GO

SELECT * FROM vw_ProposalAssignmentSummary;
SELECT * FROM vw_ProposalAssignmentSummary WHERE ProposalStatus = 'Pending';
SELECT * FROM vw_ProposalAssignmentSummary WHERE AssignmentStatus = 'In Progress';
osalStatus = 'Pending';
SELECT * FROM vw_ProposalAssignmentSummary WHERE AssignmentStatus = 'In Progress';
