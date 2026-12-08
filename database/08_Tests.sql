--Inserting Sample Data
SELECT * FROM [USER];
SELECT * FROM USER_PHONE;
SELECT * FROM CLIENT;
SELECT * FROM FREELANCER;
SELECT * FROM ADMIN;
SELECT * FROM MANAGER;

SELECT * FROM AISKILL;
SELECT * FROM AISERVICE;
SELECT * FROM PROJECT;
SELECT * FROM PROJECT_REQUIREMENT;
SELECT
    P.projectID,
    P.title,
    S.skillID,
    S.skillName
FROM PROJECT_AISKILL PS -- = temporary short name (alias)
JOIN PROJECT P
    ON PS.projectID = P.projectID
JOIN AISKILL S
    ON PS.skillID = S.skillID
ORDER BY P.projectID;
SELECT
    F.UserID,
    F.Bio,
    S.skillID,
    S.skillName,
    FS.Exp_years
FROM FREELANCER_AISKILL FS --FS = temporary short name (alias)
JOIN FREELANCER F
    ON FS.freelancerUserID = F.UserID
JOIN AISKILL S
    ON FS.skillID = S.skillID;
    SELECT
    F.UserID,
    F.Bio,
    S.serviceID,
    S.serviceName,
    S.category
FROM FREELANCER_AISERVICE FS 
JOIN FREELANCER F
    ON FS.freelancerUserID = F.UserID
JOIN AISERVICE S
    ON FS.serviceID = S.serviceID;

SELECT * FROM PROPOSAL;
SELECT * FROM ASSIGNMENT;


--Triggers
INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years) VALUES (1, 'Should fail!', 3000, 1);
SELECT * FROM FREELANCER;
INSERT INTO CLIENT (UserID, organization_name, client_type) VALUES (2, 'Should fail!', 'Organization');
SELECT * FROM CLIENT;
INSERT INTO ADMIN (UserID, Access_level) VALUES (5, 'Full');
SELECT * FROM ADMIN;
INSERT INTO MANAGER (UserID, Department) VALUES (8, 'Operations');
SELECT * FROM MANAGER;


--Functions
SELECT UserID, dbo.fn_FreelancerAcceptanceRate(UserID) AS AcceptanceRatePercent
FROM FREELANCER;


--Views
SELECT * FROM vw_UserProfileSummary;
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Client';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Freelancer';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Admin';
SELECT * FROM vw_UserProfileSummary WHERE Role = 'Manager';

SELECT * FROM dbo.vw_ProposalAssignmentSummary;


--Stored procedures
SELECT *FROM PROJECT
WHERE title = 'AI Resume Screening System';