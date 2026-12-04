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

