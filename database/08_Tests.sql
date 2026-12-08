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

