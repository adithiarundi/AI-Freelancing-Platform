-- Member 01: Teesha Udari
DECLARE @pw VARCHAR(255) = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Welcome@123'), 2);

INSERT INTO [USER] (Fname, Lname, Email, country, password_hash, Role, Account_Status) VALUES
('Nimal', 'Perera', 'nimal@lankaretail.com', 'Sri Lanka', @pw, 'Client', 'Active'),
('Kasun', 'Fernando', 'kasun.f@gmail.com', 'Sri Lanka', @pw, 'Freelancer', 'Active'),
('Sarah', 'Johnson', 'sarah.johnson@lemon.co.uk', 'United Kingdom', @pw, 'Client', 'Active'),
('Priya', 'Sharma', 'priyasharma@mail.com', 'India', @pw, 'Freelancer', 'Active'),
('Michael', 'Chen','m.chen@fidz.sg', 'Singapore', @pw, 'Manager', 'Active'),
('Ahmed', 'Ali', 'ali.ahmed@mail.com', 'Egypt', @pw, 'Freelancer', 'Active'),
('Emi', 'Davis', 'emidavis@greenleaf.com.au', 'Australia', @pw, 'Client', 'Active'),
('Tharushi', 'Silva', 'tharushi.s@gmail.com', 'Sri Lanka', @pw, 'Admin', 'Active'),
('Carlos', 'Sainz', 'carlossainz@jelo.com.br', 'Brazil', @pw, 'Client', 'Active'),
('Anna', 'Kowalski', 'anna.k@mail.com', 'Poland', @pw, 'Manager', 'Active'),
('David', 'Lee', 'dav.lee@mail.com', 'Canada', @pw, 'Admin', 'Active'),
('Rohan', 'Mehta', 'rohan.m@mail.com', 'India', @pw, 'Freelancer', 'Active'),
('Fatima', 'Khan', 'fatimak@mediapipe.ae', 'UAE', @pw, 'Manager', 'Inactive'),
('Lucas', 'Martines', 'lucas.m@mail.com', 'France', @pw, 'Client', 'Active'),
('Hishuka', 'Tanaka', 'h.tanaka@sakura.jp', 'Japan', @pw, 'Manager', 'Active'),
('Nadeesha', 'Jayawardhana', 'nadeesha.j@yahoo.com', 'Sri Lanka', @pw, 'Manager', 'Active'),
('Olivia', 'Brian', 'oliviabrian@mail.com', 'USA', @pw, 'Client', 'Active'),
('Daniel', 'Smith', 'd.smith@mail.com', 'Nigeria', @pw, 'Freelancer', 'Inactive'),
('Sofia', 'Gonzalez', 'sofia.g@roses.it', 'Italy', @pw, 'Client', 'Active'),
('Maya', 'Patel', 'mpatel@mail.com', 'India', @pw, 'Freelancer', 'Active');

INSERT INTO USER_PHONE (UserID, phone) VALUES
(1, '+94771234567'),
(1, '+94711234567'),
(2, '+94761234567'),
(2, '+94778910112'),
(3, '+447911123456'),
(4, '+919876543210'),
(5, '+6598765432'),
(6, '+201234567'),
(7, '+61400123456'),
(8, '+94771234569'),
(9, '+551198765432'),
(10, '+48512345678'),
(11, '+14161234567'),
(12, '+91987645729'),
(13, '+9712121212'),
(14, '+33123456789'),
(15, '+81312345678'),
(16, '+94776289242'),
(17, '+12125551233'),
(18, '+23481237835'),
(19, '+39771234568'),
(20, '+91689275325');

INSERT INTO CLIENT (UserID, organization_name, client_type) VALUES
(1, 'Ceylon Retailers', 'Organization'),
(3, 'Lemon Digital', 'Organization'),
(7, 'Greenleaf Solutions', 'Organization'),
(9, 'Jelo Brazil', 'Organization'),
(14, NULL, 'Individual'),
(17, NULL, 'Individual'),
(19, 'Roses Italia', 'Organization');

INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years) VALUES
(2, 'Full-stack AI engineer focused on NLP and chatbot development', 4500.00, 5),
(4, 'Machine learning engineer specializing in predictive modelling',6000.00, 7),
(6, 'Computer vision and deep learning researcher', 5500.00, 6),
(12, 'Recommendation systems and ML pipeline developer', 5000.00, 4),
(18, 'Speech recognition and audio ML developer', 4000.00, 4),
(20, 'Deep learning engineer experienced in image classification', 5200.00, 5);

INSERT INTO ADMIN (UserID, Access_level) VALUES
(8, 'Full'),
(11, 'Limited');

INSERT INTO MANAGER (UserID, Department) VALUES
(5, 'Operations'),
(10, 'Finance'),
(13, 'Analytics'),
(15, 'Customer Support'),
(16, 'Marketing');

/* RECORD COUNTS IN CLIENT, FREELANCER, ADMIN, MANAGER TABLES: These 4 tables are specializations of [USER], so each one can only hold users who have the matching role. 
The [USER] table has 20 records in total divided as - Client = 7, Freelancer = 6, Admin = 2, Manager = 5. Because each user belongs to exactly one role, the 4 role tables
share those 20 records and cannot each reach 10 without duplicating users or creating 40 users. 10 records per table would also give an unrealistic number of admins and managers. 
The parent table [USER] meets the minimum of 10 records. */

-- Member 02: Adithi Arundi
INSERT INTO AISKILL(skillName,GenAI,ML,DL,NLP,ComputerVision,DataAnalytics) VALUES
('Generative AI', 1, 0, 0, 0, 0, 0),
('Machine Learning', 0, 1, 0, 0, 0, 0),
('Deep Learning', 0, 0, 1, 0, 0, 0),
('Natural Language Processing', 0, 0, 0, 1, 0, 0),
('Computer Vision', 0, 0, 0, 0, 1, 0),
('Data Analytics', 0, 0, 0, 0, 0, 1),
('Neural Networks', 0, 0, 1, 0, 0, 0),
('Chatbot Development', 1, 0, 0, 1, 0, 0),
('Image Recognition', 0, 0, 1, 0, 1, 0),
('Predictive Modelling', 0, 1, 0, 0, 0, 1);

INSERT INTO AISERVICE(serviceName,description,category) VALUES
('AI Chatbot Development', 'Development of intelligent chatbots', 'Generative AI'),
('Image Recognition', 'Recognition of objects in images', 'Computer Vision'),
('Predictive Analytics', 'Prediction using historical data', 'Machine Learning'),
('Text Analysis', 'Analysis of text documents', 'NLP'),
('Data Visualization', 'Visual representation of datasets', 'Data Analytics'),
('Speech Recognition', 'Conversion of speech into text', 'Deep Learning'),
('Recommendation System', 'Personalized product recommendations', 'Machine Learning'),
('Face Detection', 'Detection of human faces in images', 'Computer Vision'),
('AI Content Generation', 'Automatic generation of content', 'Generative AI'),
('Sentiment Analysis', 'Identification of opinions in text', 'NLP');

INSERT INTO PROJECT(clientID,description,postDate,title,deadline,budget,status) VALUES
(1, 'Develop an AI chatbot for an online store', GETDATE(), 'E-Commerce AI Chatbot', '2027-01-30', 500000, 'Open'),
(7, 'Predict house prices using historical data', GETDATE(), 'House Price Prediction', '2027-02-15', 750000, 'Open'),
(9, 'Build a facial recognition application', GETDATE(), 'Facial Recognition System', '2027-02-20', 900000, 'In Progress'),
(3, 'Analyse customer reviews and opinions', GETDATE(), 'Customer Sentiment Analysis', '2027-03-01', 450000, 'Open'),
(1, 'Create a product recommendation system', GETDATE(), 'Product Recommendation System', '2027-03-10', 800000, 'Open'),
(17, 'Develop a speech recognition application', GETDATE(), 'Speech Recognition Application', '2027-03-15', 650000, 'Completed'),
(19, 'Detect fraudulent financial transactions', GETDATE(), 'Financial Fraud Detection', '2027-03-20', 1000000, 'In Progress'),
(14, 'Classify images using deep learning', GETDATE(), 'Image Classification', '2027-04-01', 550000, 'Open'),
(3, 'Generate marketing content using AI', GETDATE(), 'AI Content Generator', '2027-04-10', 600000, 'Canceled'),
(7, 'Build an interactive business dashboard', GETDATE(), 'Business Intelligence Dashboard', '2027-04-20', 700000, 'Open');

INSERT INTO PROJECT_REQUIREMENT (projectID, description)
SELECT projectID, 'The system must provide an easy-to-use interface'
FROM PROJECT WHERE title = 'E-Commerce AI Chatbot'
UNION ALL 
SELECT projectID, 'The system must predict house prices accurately'
FROM PROJECT
WHERE title = 'House Price Prediction'
UNION ALL
SELECT projectID, 'The system must detect faces from uploaded images'
FROM PROJECT
WHERE title = 'Facial Recognition System'
UNION ALL
SELECT projectID, 'The system must classify positive and negative reviews'
FROM PROJECT
WHERE title = 'Customer Sentiment Analysis'
UNION ALL
SELECT projectID, 'The system must recommend relevant products'
FROM PROJECT
WHERE title = 'Product Recommendation System'
UNION ALL
SELECT projectID, 'The system must convert speech into text'
FROM PROJECT
WHERE title = 'Speech Recognition Application'
UNION ALL
SELECT projectID, 'The system must identify suspicious transactions'
FROM PROJECT
WHERE title = 'Financial Fraud Detection'
UNION ALL
SELECT projectID, 'The system must classify uploaded images'
FROM PROJECT
WHERE title = 'Image Classification'
UNION ALL
SELECT projectID, 'The system must generate marketing content'
FROM PROJECT
WHERE title = 'AI Content Generator'
UNION ALL
SELECT projectID, 'The system must display business data visually'
FROM PROJECT
WHERE title = 'Business Intelligence Dashboard';


INSERT INTO PROJECT_AISKILL(projectID, skillID)
SELECT P.projectID, S.skillID
FROM PROJECT P
JOIN AISKILL S
    ON
    (P.title = 'E-Commerce AI Chatbot'
        AND S.skillName IN ('Generative AI', 'Chatbot Development'))

    OR (P.title = 'House Price Prediction'
        AND S.skillName IN ('Machine Learning', 'Predictive Modelling'))

    OR (P.title = 'Facial Recognition System'
        AND S.skillName IN ('Computer Vision', 'Deep Learning'))

    OR (P.title = 'Customer Sentiment Analysis'
        AND S.skillName IN ('Natural Language Processing', 'Data Analytics'))

    OR (P.title = 'Product Recommendation System'
        AND S.skillName IN ('Machine Learning', 'Data Analytics'))

    OR (P.title = 'Speech Recognition Application'
        AND S.skillName IN ('Deep Learning', 'Natural Language Processing'))

    OR (P.title = 'Financial Fraud Detection'
        AND S.skillName IN ('Machine Learning', 'Data Analytics'))

    OR (P.title = 'Image Classification'
        AND S.skillName IN ('Computer Vision', 'Deep Learning'))

    OR (P.title = 'AI Content Generator'
        AND S.skillName IN ('Generative AI', 'Natural Language Processing'))

    OR (P.title = 'Business Intelligence Dashboard'
        AND S.skillName IN ('Data Analytics', 'Machine Learning'));

INSERT INTO FREELANCER_AISKILL(freelancerUserID, skillID, Exp_years)
SELECT v.fid, s.skillID, v.yrs
FROM (VALUES
    (2, 'Natural Language Processing', 5),
    (2, 'Deep Learning', 5),
    (2, 'Generative AI', 3),
    (4, 'Machine Learning', 7),
    (4, 'Deep Learning', 6),
    (4, 'Data Analytics', 4),
    (6, 'Computer Vision', 6),
    (6, 'Deep Learning', 5),
    (6, 'Generative AI', 5),
    (6, 'Neural Networks', 4),
    (12, 'Machine Learning', 4),
    (12, 'Data Analytics', 3),
    (12, 'Neural Networks', 3),
    (18, 'Deep Learning', 4),
    (18, 'Natural Language Processing', 3),
    (18, 'Neural Networks', 3),
    (20, 'Deep Learning',5),
    (20, 'Machine Learning', 5),
    (20, 'Computer Vision', 4)
) AS v(fid, skillName, yrs)
JOIN AISKILL s on s.skillName = v.skillName;

INSERT INTO FREELANCER_AISERVICE (freelancerUserID, serviceID)
SELECT v.fid, s.serviceID
FROM (VALUES
    (2, 'AI Chatbot Development'),
    (2, 'Text Analysis'),
    (2, 'Sentiment Analysis'),
    (2, 'AI Content Generation'),
    (4, 'Predictive Analytics'),
    (4, 'Data Visualization'),
    (6, 'Image Recognition'),
    (6, 'Face Detection'),
    (12, 'Recommendation System'),
    (12, 'Predictive Analytics'),
    (18, 'Speech Recognition'),
    (18, 'Text Analysis'),
    (20, 'Image Recognition'),
    (20, 'Face Detection')
) AS v(fid, serviceName)
JOIN AISERVICE s ON s.serviceName = v.serviceName;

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

-- 1. Remove the old single-freelancer records
DELETE FROM FREELANCER_AISKILL;
DELETE FROM FREELANCER_AISERVICE;

-- 2. Assign realistic skills to all 6 freelancers (IDs: 2, 4, 6, 12, 18, 20)
INSERT INTO FREELANCER_AISKILL (freelancerUserID, skillID, Exp_years)
VALUES
    -- Freelancer 2 (NLP & Chatbot engineer, 5 yrs exp)
    (2, (SELECT skillID FROM AISKILL WHERE skillName = 'Natural Language Processing'), 5),
    (2, (SELECT skillID FROM AISKILL WHERE skillName = 'Chatbot Development'), 4),
    (2, (SELECT skillID FROM AISKILL WHERE skillName = 'Generative AI'), 3),

    -- Freelancer 4 (ML & Predictive modelling, 7 yrs exp)
    (4, (SELECT skillID FROM AISKILL WHERE skillName = 'Machine Learning'), 7),
    (4, (SELECT skillID FROM AISKILL WHERE skillName = 'Predictive Modelling'), 6),
    (4, (SELECT skillID FROM AISKILL WHERE skillName = 'Data Analytics'), 5),

    -- Freelancer 6 (Computer vision & DL researcher, 6 yrs exp)
    (6, (SELECT skillID FROM AISKILL WHERE skillName = 'Computer Vision'), 6),
    (6, (SELECT skillID FROM AISKILL WHERE skillName = 'Deep Learning'), 5),
    (6, (SELECT skillID FROM AISKILL WHERE skillName = 'Image Recognition'), 5),

    -- Freelancer 12 (Recommendation systems & ML pipelines, 4 yrs exp)
    (12, (SELECT skillID FROM AISKILL WHERE skillName = 'Machine Learning'), 4),
    (12, (SELECT skillID FROM AISKILL WHERE skillName = 'Data Analytics'), 4),

    -- Freelancer 18 (Speech recognition & audio ML, 4 yrs exp)
    (18, (SELECT skillID FROM AISKILL WHERE skillName = 'Deep Learning'), 4),
    (18, (SELECT skillID FROM AISKILL WHERE skillName = 'Natural Language Processing'), 3),

    -- Freelancer 20 (Deep learning & image classification, 5 yrs exp)
    (20, (SELECT skillID FROM AISKILL WHERE skillName = 'Deep Learning'), 5),
    (20, (SELECT skillID FROM AISKILL WHERE skillName = 'Computer Vision'), 4),
    (20, (SELECT skillID FROM AISKILL WHERE skillName = 'Neural Networks'), 4);

-- 3. Assign matching services to all 6 freelancers
INSERT INTO FREELANCER_AISERVICE (freelancerUserID, serviceID)
VALUES
    -- Freelancer 2
    (2, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'AI Chatbot Development')),
    (2, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'AI Content Generation')),
    (2, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Sentiment Analysis')),

    -- Freelancer 4
    (4, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Predictive Analytics')),
    (4, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Data Visualization')),

    -- Freelancer 6
    (6, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Image Recognition')),
    (6, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Face Detection')),

    -- Freelancer 12
    (12, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Recommendation System')),
    (12, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Predictive Analytics')),

    -- Freelancer 18
    (18, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Speech Recognition')),
    (18, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Text Analysis')),

    -- Freelancer 20
    (20, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Image Recognition')),
    (20, (SELECT serviceID FROM AISERVICE WHERE serviceName = 'Face Detection'));
