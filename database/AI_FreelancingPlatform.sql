-- Member 02: Adithi Arundi
CREATE DATABASE AI_FreelancingPlatform;
GO
USE AI_FreelancingPlatform;

--Member 01: Teesha Udari
CREATE TABLE [USER] (
    UserID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    Fname VARCHAR(100) NOT NULL,
    Lname VARCHAR(100) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    country VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    Role VARCHAR(20) NOT NULL,
    Account_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    Created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT CK_USER_Email CHECK (Email LIKE '_%@_%._%'),
    CONSTRAINT CK_USER_Role CHECK (Role IN ('Freelancer', 'Client', 'Admin', 'Manager')),
    CONSTRAINT CK_USER_Status CHECK (Account_Status IN ('Active', 'Inactive'))  
);

CREATE TABLE USER_PHONE (
    UserID INT NOT NULL,
    phone VARCHAR(15) NOT NULL,
    PRIMARY KEY (UserID, phone),
    CONSTRAINT UQ_USER_PHONE_phone UNIQUE (phone),
    CONSTRAINT FK_USER_PHONE_USER FOREIGN KEY (UserID) REFERENCES [USER] (UserID) ON DELETE CASCADE,
    CONSTRAINT CK_USER_PHONE_format CHECK (phone NOT LIKE '%[^0-9+]%' AND LEN(phone) BETWEEN 9 AND 13)
);

CREATE TABLE CLIENT (
    UserID INT PRIMARY KEY,
    organization_name VARCHAR(200),
    client_type VARCHAR(30) NOT NULL,
    CONSTRAINT FK_CLIENT_USER FOREIGN KEY (UserID) REFERENCES [USER] (UserID) ON DELETE CASCADE,
    CONSTRAINT CK_CLIENT_type CHECK (client_type IN ('Individual', 'Organization')),
    CONSTRAINT CK_CLIENT_org CHECK (client_type = 'Individual' OR (organization_name IS NOT NULL AND LEN(LTRIM(RTRIM(organization_name))) > 0))
);

CREATE TABLE FREELANCER (
    UserID INT PRIMARY KEY,
    Bio VARCHAR(2000),
    hourly_rate DECIMAL(10,2) NOT NULL,
    experience_years INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_FREELANCER_USER FOREIGN KEY (UserID) REFERENCES [USER] (UserID) ON DELETE CASCADE,
    CONSTRAINT CK_FREELANCER_rate CHECK (hourly_rate > 0),
    CONSTRAINT CK_FREELANCER_exp CHECK (experience_years BETWEEN 0 AND 50)
);

CREATE TABLE ADMIN (
    UserID INT PRIMARY KEY,
    Access_level VARCHAR(20) NOT NULL,
    CONSTRAINT FK_ADMIN_USER FOREIGN KEY (UserID) REFERENCES [USER] (UserID) ON DELETE CASCADE,
    CONSTRAINT CK_ADMIN_level CHECK (Access_level IN ('Full', 'Limited'))
);

CREATE TABLE MANAGER (
    UserID INT PRIMARY KEY,
    Department VARCHAR(50) NOT NULL,
    CONSTRAINT FK_MANAGER_USER FOREIGN KEY (UserID) REFERENCES [USER] (UserID) ON DELETE CASCADE
);

--Member 02: Adithi Arundi
CREATE TABLE AISKILL(
	skillID INT  IDENTITY(1,1) PRIMARY KEY NOT NULL,
	skillName VARCHAR (5000) NOT NULL,
	GenAI BIT NOT NULL DEFAULT 0,
    ML BIT NOT NULL DEFAULT 0,
    DL BIT NOT NULL DEFAULT 0,
    NLP BIT NOT NULL DEFAULT 0,
    ComputerVision BIT NOT NULL DEFAULT 0,
    DataAnalytics BIT NOT NULL DEFAULT 0
);

CREATE TABLE AISERVICE (
	serviceID INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
	serviceName VARCHAR (5000) NOT NULL,
	description VARCHAR (4000),
	category VARCHAR(4000) NOT NULL,
    CONSTRAINT CK_AISERVICE_category CHECK (category IN ('Machine Learning','Deep Learning','NLP','Computer Vision','Generative AI','Data Analytics'))
);

CREATE TABLE PROJECT(
	projectID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	clientID INT NOT NULL,
	description VARCHAR (5000),
	postDate DATE DEFAULT GETDATE(),
	title VARCHAR (5000) NOT NULL,
	deadline DATE NOT NULL,
	budget DECIMAL(12,2) NOT NULL,
	status VARCHAR (4000) DEFAULT 'Open',
	CONSTRAINT FK_PROJECT_CLIENT FOREIGN KEY(clientID) REFERENCES CLIENT(UserID),
    CONSTRAINT CK_PROJECT_Budget CHECK (budget >= 0),
    CONSTRAINT CK_PROJECT_Status CHECK (status IN ('Open', 'In Progress','Completed','Canceled')),
    CONSTRAINT CK_PROJECT_Deadline CHECK (deadline >= postDate)
);

CREATE TABLE PROJECT_REQUIREMENT(
    requirementID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    projectID INT NOT NULL,
    description VARCHAR(5000),
    FOREIGN KEY (projectID) REFERENCES PROJECT(projectID)
);

CREATE TABLE PROJECT_AISKILL(
    skillID INT NOT NULL,
    projectID INT NOT NULL,
    PRIMARY KEY (skillID,projectID),
    FOREIGN KEY (skillID) REFERENCES AISKILL(skillID),
    FOREIGN KEY (projectID) REFERENCES PROJECT(projectID)
);

CREATE TABLE FREELANCER_AISKILL (
    freelancerUserID INT NOT NULL,
    skillID INT NOT NULL,
    Exp_years INT,
    PRIMARY KEY (freelancerUserID, skillID),
    FOREIGN KEY (freelancerUserID) REFERENCES FREELANCER(UserID),
    FOREIGN KEY (skillID) REFERENCES AISKILL(skillID)
);

CREATE TABLE FREELANCER_AISERVICE(
    freelancerUserID INT NOT NULL,
    serviceID INT NOT NULL,
    PRIMARY KEY (freelancerUserID, serviceID),
    FOREIGN KEY (freelancerUserID) REFERENCES FREELANCER(UserID),
    FOREIGN KEY (serviceID) REFERENCES AISERVICE(serviceID)
);

--Member 03: Mewni Kulathunga
CREATE TABLE PROPOSAL (
    proposalID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    UserID INT NOT NULL,
    estimated_days INT NOT NULL,
    cover_letter VARCHAR(5000) NOT NULL,
    submitted_date DATE NOT NULL DEFAULT GETDATE(),
    status VARCHAR (100) DEFAULT 'Pending',
    FOREIGN KEY (UserID) REFERENCES FREELANCER (UserID),
    FOREIGN KEY (projectID) REFERENCES PROJECT (projectID),
    CHECK (status IN('Pending', 'Accepted', 'Rejected')),
    CHECK (estimated_days > 0),
    CONSTRAINT UQ_PROPOSAL_Project_Freelancer UNIQUE (projectID, UserID),
    CONSTRAINT CK_PROPSAL_cover CHECK (LEN(LTRIM(RTRIM(cover_letter))) > 0)

);

CREATE TABLE ASSIGNMENT (
    assignmentID INT IDENTITY(1,1) PRIMARY KEY,
    proposalID INT NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    status VARCHAR(100) DEFAULT 'Assigned',
    agreedAmount DECIMAL(12,2) NOT NULL CONSTRAINT DF_ASSIGNMENT_agreed DEFAULT 0,
    amountPaid DECIMAL(12,2) NOT NULL CONSTRAINT DF_ASSIGNMENT_paid DEFAULT 0,
    outstandingAmount DECIMAL(12,2) NOT NULL CONSTRAINT DF_ASSIGNMENT_out DEFAULT 0,
    CONSTRAINT UQ_ASSIGNMENT_proposal UNIQUE (proposalID),
    FOREIGN KEY (proposalID) REFERENCES PROPOSAL(proposalID),
    CHECK (status IN ('Assigned', 'In Progress', 'Completed', 'Canceled')),
    CHECK (endDate >= startDate),
    CONSTRAINT CK_ASSIGNMENT_amounts CHECK (agreedAmount >= 0 AND amountPaid >= 0)

);

--Member 04: Chavini Dinisha
CREATE TABLE PAYMENT
(
    paymentID INT IDENTITY(1,1) PRIMARY KEY,
    assignmentID INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    [status] VARCHAR(30) NOT NULL DEFAULT 'Pending',
    [date] DATETIME DEFAULT GETDATE(),
    [method] VARCHAR(50) NOT NULL,

    CONSTRAINT FK_PAYMENT_ASSIGNMENT FOREIGN KEY (assignmentID) REFERENCES ASSIGNMENT(assignmentID),

    CONSTRAINT CHK_PAYMENT_AMOUNT
        CHECK (amount > 0),

    CONSTRAINT CHK_PAYMENT_STATUS
        CHECK ([status] IN ('Pending','Completed','Failed','Refunded')),

    CONSTRAINT CHK_PAYMENT_METHOD
        CHECK ([method] IN ('Bank Transfer', 'Credit Card', 'Cash'))
);

CREATE INDEX IX_PAYMENT_assignment ON PAYMENT(assignmentID);

CREATE TABLE REVIEW
(
    reviewID INT IDENTITY(1,1) PRIMARY KEY,
    assignmentID INT NOT NULL,
    reviewerID INT NOT NULL,
    rating INT NOT NULL,
    comment VARCHAR(1000),
    reviewDate DATETIME DEFAULT GETDATE(),

    CONSTRAINT FK_REVIEW_ASSIGNMENT FOREIGN KEY (assignmentID) REFERENCES ASSIGNMENT(assignmentID),
    CONSTRAINT FK_REVIEW_REVIEWER FOREIGN KEY (reviewerID) REFERENCES [USER](UserID),
    CONSTRAINT UQ_REVIEW_assignment_reviewer UNIQUE (assignmentID, reviewerID),
    CONSTRAINT CHK_REVIEW_RATING
        CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE PROJECT_TRACKING
(
    trackingID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    projectStatus VARCHAR(30) NOT NULL,
    progressPercentage INT NOT NULL DEFAULT 0,
    updatedDate DATETIME DEFAULT GETDATE(),
    statusDescription VARCHAR(1000),

    CONSTRAINT FK_TRACKING_PROJECT FOREIGN KEY (projectID) REFERENCES PROJECT(projectID) ON DELETE CASCADE,
    CONSTRAINT CHK_TRACKING_PROGRESS
        CHECK (progressPercentage BETWEEN 0 AND 100),

    CONSTRAINT CHK_TRACKING_STATUS
        CHECK (projectStatus IN ('Open','In Progress','Completed','Canceled'))
);
CREATE INDEX IX_TRACKING_project ON PROJECT_TRACKING(projectID);

--Member 01: Teesha Udari
CREATE TABLE COMPLAINT (
    complaintID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    AdminUserID INT NULL,
    Description VARCHAR(2000) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT'Open',
    Raised_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_COMPLAINT_USER FOREIGN KEY (UserID) REFERENCES [USER](UserID),
    CONSTRAINT FK_COMPLAINT_ADMIN FOREIGN KEY (AdminUserID) REFERENCES ADMIN(UserID),
    CONSTRAINT CK_COMPLAINT_Status CHECK (Status IN ('Open', 'In Review', 'Resolved', 'Rejected')),
    CONSTRAINT CK_COMPLAINT_Desc CHECK (LEN(LTRIM(RTRIM(Description))) > 0),
    CONSTRAINT CK_COMPLAINT_AdminAssigned CHECK (Status = 'Open' OR AdminUserID IS NOT NULL)
);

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
(1, 'Develop an AI chatbot for an online store', '2026-10-28', 'E-Commerce AI Chatbot', '2027-01-30', 500000, 'Open'),
(7, 'Predict house prices using historical data', '2026-11-02', 'House Price Prediction', '2027-02-15', 750000, 'Open'),
(9, 'Build a facial recognition application', '2026-10-01', 'Facial Recognition System', '2027-02-20', 900000, 'In Progress'),
(3, 'Analyse customer reviews and opinions', '2026-11-08', 'Customer Sentiment Analysis', '2027-03-01', 450000, 'Open'),
(1, 'Create a product recommendation system', '2026-11-12', 'Product Recommendation System', '2027-03-10', 800000, 'Open'),
(17, 'Develop a speech recognition application', '2026-08-10', 'Speech Recognition Application', '2027-03-15', 650000, 'Completed'),
(19, 'Detect fraudulent financial transactions', '2026-10-05', 'Financial Fraud Detection', '2027-03-20', 1000000, 'In Progress'),
(14, 'Classify images using deep learning', '2026-11-15', 'Image Classification', '2027-04-01', 550000, 'Open'),
(3, 'Generate marketing content using AI', '2026-09-25', 'AI Content Generator', '2027-04-10', 600000, 'Canceled'),
(7, 'Build an interactive business dashboard', '2026-11-20', 'Business Intelligence Dashboard', '2027-04-20', 700000, 'Open');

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

--Member 03: Mewni Kulathunga
INSERT INTO PROPOSAL (projectID, UserID, estimated_days, cover_letter, submitted_date, status) VALUES
    (3,6,60,'I have delivered face detection and recognition systems using deep learning and will lead this build.','2026-10-15','Accepted'),
    (3,20,75,'I can handle model training, optimisation and accuracy testing for the recognition system.','2026-10-16','Accepted'),
    (6,18,40,'I specialise in speech recognition and audio ML and can deliver a working application.','2026-08-25','Accepted'),
    (6,2,45,'I will handle the language-model post-processing and transcription clean-up.','2026-08-26','Accepted'),
    (6,12,50,'I can build the ML pipeline and deployment for the speech application.','2026-08-27','Accepted'),
    (7,4,65,'I will design the fraud detection models using anomaly detection and supervised classification.','2026-10-20','Accepted'),
    (7,2,50,'I can add text-based signal analysis for transaction descriptions.','2026-10-21','Accepted'),
    (7,6,70,'I can build the monitoring and evaluation tooling for the detection models.','2026-10-22','Accepted'),
    (9,20,40,'I can build the generative content pipeline using fine-tuned models.','2026-10-05','Accepted'),
    (9,2,45,'I will handle prompt design and content quality evaluation.','2026-10-06','Accepted'),
    (1,2,30,'I have built several retail chatbots and can integrate it with your product catalogue.','2026-11-05','Pending'),
    (1,12,45,'I can build the chatbot backend and recommendation hooks.','2026-11-07','Rejected'),
    (2,4,50,'I will build and validate the price model using cross-validated regression methods.','2026-11-10','Pending'),
    (4,2,25,'I have delivered sentiment analysis solutions using transformer-based models.','2026-11-14','Rejected'),
    (5,4,65,'I can design a hybrid recommender using predictive models.','2026-11-19','Rejected');

INSERT INTO ASSIGNMENT(proposalID, startDate, endDate, status, agreedAmount, amountPaid, outstandingAmount)
VALUES
    (1,'2026-11-14','2027-01-13','In Progress',450000.00,0,450000.00),
    (2,'2026-11-19','2027-02-02','In Progress',450000.00,0,450000.00),
    (3,'2026-09-05','2026-10-15','Completed',216666.67,216666.67,0),
    (4,'2026-09-10','2026-10-25','Completed',216666.67,216666.67,0),
    (5,'2026-09-15','2026-11-04','Completed',216666.66,216666.66,0),
    (6,'2026-11-04','2027-01-08','In Progress',333333.34,0,333333.34),
    (7,'2026-11-09','2026-12-29','In Progress',333333.33,0,333333.33),
    (8,'2026-12-06','2027-02-14','Assigned',333333.33,0,333333.33),
    (9,'2026-10-25','2026-12-04','Canceled',300000.00,0,300000.00),
    (10,'2026-10-25','2026-12-09','Canceled',300000.00,0,300000.00);

--Member 04: Chavini Dinisha
INSERT INTO PAYMENT
(assignmentID, amount, [status], [date], [method])
VALUES
(1,150000.00,'Completed','2026-11-15','Bank Transfer'),
(1,100000.00,'Completed','2026-11-28','Bank Transfer'),
(1,50000.00,'Pending','2026-12-04','Credit Card'),
(2,200000.00,'Completed','2026-11-20','Bank Transfer'),
(2,50000.00,'Failed','2026-12-01','Credit Card'),
(3,100000.00,'Completed','2026-09-06','Bank Transfer'),
(3,116666.67,'Completed','2026-10-16','Bank Transfer'),
(4,100000.00,'Completed','2026-09-11','Credit Card'),
(4,116666.67,'Completed','2026-10-26','Credit Card'),
(5,216666.66,'Completed','2026-11-05','Bank Transfer'),
(6,100000.00,'Completed','2026-11-05','Bank Transfer'),
(7,80000.00,'Completed','2026-11-10','Credit Card'),
(7,50000.00,'Pending','2026-12-12','Credit Card'),
(8,50000.00,'Pending','2026-12-08','Bank Transfer'),
(9,40000.00,'Completed','2026-10-26','Credit Card'),
(10,20000.00,'Failed','2026-10-27','Credit Card');

-- Member 02: Adithi Arundi - Project 11: a second fully completed project so REVIEW has enough valid (Completed) assignments
IF NOT EXISTS (SELECT 1 FROM PROJECT WHERE title = 'Customer Churn Prediction')
BEGIN
    INSERT INTO PROJECT (clientID, description, postDate, title, deadline, budget, status)
    VALUES (14, 'Predict which subscription customers are likely to cancel', '2026-06-01',
            'Customer Churn Prediction', '2026-09-30', 400000, 'Completed');

    DECLARE @pid INT = SCOPE_IDENTITY();

    INSERT INTO PROJECT_REQUIREMENT (projectID, description)
    VALUES (@pid, 'The model must flag at-risk customers with at least 80% accuracy');

    INSERT INTO PROJECT_AISKILL (projectID, skillID)
    SELECT @pid, skillID FROM AISKILL
    WHERE skillName IN ('Machine Learning', 'Predictive Modelling');

    INSERT INTO PROPOSAL (projectID, UserID, estimated_days, cover_letter, submitted_date, status) VALUES
    (@pid, 4,  55, 'I will build the churn models using gradient boosting and customer behaviour features.','2026-06-08','Accepted'),
    (@pid, 12, 50, 'I can build the data pipeline and deploy the churn scoring service.','2026-06-09','Accepted');

    INSERT INTO ASSIGNMENT (proposalID, startDate, endDate, status, agreedAmount, amountPaid, outstandingAmount)
    SELECT proposalID, '2026-06-15', '2026-08-10', 'Completed', 200000.00, 200000.00, 0
    FROM PROPOSAL WHERE projectID = @pid;

    INSERT INTO PAYMENT (assignmentID, amount, [status], [date], [method])
    SELECT a.assignmentID, 200000.00, 'Completed', '2026-08-12', 'Bank Transfer'
    FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
    WHERE pr.projectID = @pid;

    INSERT INTO PROJECT_TRACKING (projectID, projectStatus, progressPercentage, statusDescription)
    VALUES (@pid, 'Completed', 100, 'Churn prediction model delivered and accepted.');
END;

INSERT INTO REVIEW (assignmentID, reviewerID, rating, comment, reviewDate) VALUES
(3,17,5,'Excellent speech recognition work, delivered ahead of schedule.','2026-10-16'),
(3,18, 5,'Clear requirements and prompt payment. A pleasure to work with.','2026-10-17'),
(4,17,4,'Good transcription clean-up, only minor revisions needed.', '2026-10-26'),
(4,2,4, 'Responsive client and feedback was clear and timely.', '2026-10-27'),
(5,17,5,'Solid ML pipeline and a smooth deployment.','2026-11-05'),
(5, 12, 3,'Scope grew during the project, but the final payment was on time.','2026-11-06');

--Member 01: Teesha Udari
DECLARE @a4  INT = (SELECT a.assignmentID FROM ASSIGNMENT a
                    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
                    JOIN PROJECT p ON p.projectID = pr.projectID
                    WHERE p.title = 'Customer Churn Prediction' AND pr.UserID = 4);
DECLARE @a12 INT = (SELECT a.assignmentID FROM ASSIGNMENT a
                    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
                    JOIN PROJECT p ON p.projectID = pr.projectID
                    WHERE p.title = 'Customer Churn Prediction' AND pr.UserID = 12);

INSERT INTO REVIEW (assignmentID, reviewerID, rating, comment, reviewDate) VALUES
(@a4,14,5,'Accurate churn model with clear documentation.','2026-08-11'),
(@a4,4, 4,'Well-organised client who provided the data on time.', '2026-08-12'),
(@a12,14,4,'Reliable pipeline, deployment took slightly longer.','2026-08-11'),
(@a12, 12,5,'Great collaboration and quick approvals.', '2026-08-13');

--Member 04: Chavini Dinisha
INSERT INTO PROJECT_TRACKING (projectID, projectStatus, progressPercentage, updatedDate, statusDescription) VALUES
(1,'Open',0,'2026-10-28', 'Project open for proposals.'),
(2,'Open',0,'2026-11-02','Project open for proposals.'),
(3,'Open',0,'2026-10-01','Project posted.'),
(3,'In Progress',30, '2026-11-30','Model training started.'),
(3,'In Progress',75,'2026-12-04','Facial recognition testing.'),
(4,'Open',0, '2026-11-08','Project open for proposals.'),
(5,'Open',0,'2026-11-12', 'Project open for proposals.'),
(6,'Open',0,'2026-08-10','Project posted.'),
(6,'In Progress', 50,'2026-09-30','Speech model trained.'),
(6, 'Completed',100,'2026-11-04', 'Speech recognition application delivered.'),
(7,'Open', 0,'2026-10-05', 'Project posted.'),
(7,'In Progress',80,'2026-12-03', 'Fraud detection testing.'),
(8, 'Open',0,'2026-11-15', 'Project open for proposals.'),
(9,'Open',0, '2026-09-25','Project posted.'),
(9,'Canceled',0,'2026-11-25','AI content generator project canceled.'),
(10, 'Open',0,'2026-11-20', 'Project open for proposals.');

--Member 01: Teesha Udari
INSERT INTO COMPLAINT (UserID, AdminUserID, Description, Status, Raised_date) VALUES
(3, 8, 'A payment of 20,000 for the AI Content Generator project failed, but the amount was debited from my account.','Resolved','2026-11-05'),
(3,11, 'The AI Content Generator project was canceled, yet a completed payment of 40,000 was recorded. Requesting a review and refund.','In Review','2026-11-20'),
(14,11,'My bank statement shows the final payment for my Customer Churn Prediction project was charged twice. Please check.','Resolved','2026-11-12'),
(20,8, 'The client canceled my assignment on the AI Content Generator project without notice, after I had already started work.','In Review','2026-11-25'),
(2, NULL,'My proposal on the E-Commerce AI Chatbot project has had no response from the client for several weeks.','Open', '2026-12-02'),
(9,NULL,'Delivery on the Facial Recognition System is progressing more slowly than the estimated days in the accepted proposal.','Open', '2026-12-03'),
(6,11,'The client has not answered my requirement clarification questions on the Facial Recognition System project.', 'In Review', '2026-11-28'),
(18, 8,'My freelancer account was set to Inactive by mistake. Please review and reactivate it.','In Review', '2026-11-30'),
(17,8, 'The final Speech Recognition Application was delivered without user documentation.', 'Rejected','2026-11-10'),
(12,11,'My Speech Recognition payment shows as completed, but the funds have not reached my bank account.','In Review','2026-11-15'),
(19, NULL,'One proposal on my project appears to reuse a cover letter copied from another freelancer.', 'Open', '2026-12-04'),
(7, 8,'Several freelancers contacted me outside the platform about my House Price Prediction project. Please investigate.','Resolved','2026-11-18');

-- Member 01: Teesha Udari - Validate the freelancer profile role
CREATE OR ALTER TRIGGER dbo.trg_Freelancer_ValidateRole
ON dbo.FREELANCER
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Freelancer')
        PRINT 'Error: the user must have the role Freelancer!'
    ELSE
        INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years)
        SELECT UserID, Bio, hourly_rate, experience_years FROM inserted;
END;
GO

-- Validate the client profile role
CREATE OR ALTER TRIGGER dbo.trg_Client_ValidateRole
ON CLIENT
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN [USER] u ON u.UserID = i.UserID
               WHERE u.Role <> 'Client')
        PRINT 'Error: the user must have the role Client!'
    ELSE
        INSERT INTO CLIENT (UserID, organization_name, client_type)
        SELECT UserID, organization_name, client_type FROM inserted;
END;
GO

-- Validate the admin profile role
CREATE OR ALTER TRIGGER dbo.trg_Admin_ValidateRole
ON dbo.ADMIN
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Admin')
        PRINT 'Error: the user must have the role Admin!'
    ELSE
        INSERT INTO ADMIN (UserID, Access_level)
        SELECT UserID, Access_level FROM inserted;
END;
GO

-- Validate the manager profile role
CREATE OR ALTER TRIGGER dbo.trg_Manager_ValidateRole
ON dbo.MANAGER
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS ( SELECT 1 FROM inserted i
                JOIN dbo.[USER] u ON u.UserID = i.UserID
                WHERE u.Role <> 'Manager')
        PRINT 'Error: the user must have the role Manager!'
    ELSE
        INSERT INTO MANAGER (UserID, Department)
        SELECT UserID, Department FROM inserted;
END;
GO

--Member 02 : Adithi Arundi - Trigger (Update amountPaid / outstandingAmount when a payment is recorded)
GO
CREATE OR ALTER TRIGGER dbo.trg_UpdatePaymentAmount
ON dbo.PAYMENT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Assignments touched by this statement
    DECLARE @Affected TABLE (assignmentID INT PRIMARY KEY);
    INSERT INTO @Affected
    SELECT assignmentID FROM inserted
    UNION
    SELECT assignmentID FROM deleted;

    -- 1. Reject payments that would push Completed + Pending money above the agreed amount
    IF EXISTS (
        SELECT 1
        FROM dbo.ASSIGNMENT a
        JOIN @Affected x ON x.assignmentID = a.assignmentID
        WHERE (SELECT ISNULL(SUM(p.amount), 0)
               FROM dbo.PAYMENT p
               WHERE p.assignmentID = a.assignmentID
                 AND p.[status] IN ('Completed', 'Pending')) > a.agreedAmount
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50201, 'Payment rejected: total Completed and Pending payments would exceed the assignment''s agreed amount.', 1;
    END;

    -- 2. amountPaid = sum of Completed payments; outstandingAmount = agreedAmount - amountPaid
    UPDATE a
    SET amountPaid = ISNULL(t.TotalPaid, 0),
        outstandingAmount = a.agreedAmount - ISNULL(t.TotalPaid, 0)
    FROM dbo.ASSIGNMENT a
    JOIN @Affected x ON x.assignmentID = a.assignmentID
    OUTER APPLY (SELECT SUM(p.amount) AS TotalPaid
                 FROM dbo.PAYMENT p
                 WHERE p.assignmentID = a.assignmentID
                   AND p.[status] = 'Completed') t;
END;
GO

-- One-time resync: makes ASSIGNMENT match the sample payments loaded in 03
UPDATE a
SET amountPaid = ISNULL(p.TotalPaid, 0),
    outstandingAmount = a.agreedAmount - ISNULL(p.TotalPaid, 0)
FROM dbo.ASSIGNMENT a
LEFT JOIN (SELECT assignmentID, SUM(amount) AS TotalPaid
           FROM dbo.PAYMENT WHERE [status] = 'Completed'
           GROUP BY assignmentID) p ON p.assignmentID = a.assignmentID;

GO
CREATE OR ALTER TRIGGER dbo.trg_Review_Validate
ON dbo.REVIEW
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.ASSIGNMENT a ON a.assignmentID = i.assignmentID WHERE a.[status] <> 'Completed')

    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50401, 'Reviews can only be written for completed assignments.', 1;
    END;

    IF EXISTS (SELECT 1 FROM inserted i 
               JOIN dbo.ASSIGNMENT a ON a.assignmentID = i.assignmentID
               JOIN dbo.PROPOSAL pr ON pr.proposalID = a.proposalID
               JOIN dbo.PROJECT p ON p.projectID = pr.projectID
               WHERE i.reviewerID <> pr.UserID AND i.reviewerID <> p.clientID)

    BEGIN 
        ROLLBACK TRANSACTION;
        THROW 50402, 'The reviewer must be the freelancer or the client of this assignment.', 1;
    END;
END;
GO

--Member 01: Teesha Udari
-- Block changing Role once a profile row exists 
CREATE OR ALTER TRIGGER dbo.trg_User_BlockRoleChange ON dbo.[USER] AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(Role) AND EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.UserID = i.UserID
        WHERE i.Role <> d.Role AND (
              EXISTS (SELECT 1 FROM dbo.CLIENT WHERE UserID = i.UserID)
           OR EXISTS (SELECT 1 FROM dbo.FREELANCER WHERE UserID = i.UserID)
           OR EXISTS (SELECT 1 FROM dbo.ADMIN WHERE UserID = i.UserID)
           OR EXISTS (SELECT 1 FROM dbo.MANAGER WHERE UserID = i.UserID)))
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50014, 'The role cannot be changed once the user has a role profile.', 1;
    END;
END;
GO

--Member 02: Adithi Arundi
-- Proposals only for Open projects, by active freelancers, not before the project was posted
CREATE OR ALTER TRIGGER dbo.trg_Proposal_ValidateInsert ON dbo.PROPOSAL AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.PROJECT p ON p.projectID = i.projectID WHERE p.[status] <> 'Open')
    BEGIN ROLLBACK TRANSACTION; THROW 50601, 'Proposals can only be submitted to Open projects.', 1; END;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.[USER] u ON u.UserID = i.UserID WHERE u.Account_Status <> 'Active')
    BEGIN ROLLBACK TRANSACTION; THROW 50602, 'Inactive freelancers cannot submit proposals.', 1; END;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.PROJECT p ON p.projectID = i.projectID WHERE i.submitted_date < p.postDate)
    BEGIN ROLLBACK TRANSACTION; THROW 50603, 'A proposal cannot be submitted before the project was posted.', 1; END;
END;
GO

-- Member 03: Mewni Kulathunga
-- Assignments only from Accepted proposals 
CREATE OR ALTER TRIGGER dbo.trg_Assignment_Validate ON dbo.ASSIGNMENT AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.PROPOSAL pr ON pr.proposalID = i.proposalID WHERE pr.[status] <> 'Accepted')
    BEGIN ROLLBACK TRANSACTION; THROW 50701, 'An assignment can only be created from an Accepted proposal.', 1; END;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.PROPOSAL pr ON pr.proposalID = i.proposalID WHERE i.startDate < pr.submitted_date)
    BEGIN ROLLBACK TRANSACTION; THROW 50702, 'An assignment cannot start before its proposal was submitted.', 1; END;
END;
GO

-- Member 04: Chavini Dinisha
-- Keep PROJECT.status in step with its assignments (the brief's example trigger)
CREATE OR ALTER TRIGGER dbo.trg_Assignment_SyncProjectStatus ON dbo.ASSIGNMENT AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    ;WITH Affected AS (
        SELECT DISTINCT pr.projectID
        FROM inserted i JOIN dbo.PROPOSAL pr ON pr.proposalID = i.proposalID
    ), Summary AS (
        SELECT af.projectID,
               SUM(CASE WHEN a.[status] <> 'Canceled' THEN 1 ELSE 0 END) AS ActiveCount,
               SUM(CASE WHEN a.[status] = 'Completed' THEN 1 ELSE 0 END) AS DoneCount
        FROM Affected af
        JOIN dbo.PROPOSAL pr ON pr.projectID = af.projectID
        JOIN dbo.ASSIGNMENT a ON a.proposalID = pr.proposalID
        GROUP BY af.projectID)
    UPDATE p
    SET [status] = x.NewStatus
    FROM dbo.PROJECT p
    JOIN Summary s ON s.projectID = p.projectID
    CROSS APPLY (SELECT CASE WHEN s.ActiveCount = 0 THEN 'Open'
                             WHEN s.DoneCount = s.ActiveCount THEN 'Completed'
                             ELSE 'In Progress' END AS NewStatus) x
    WHERE p.[status] IN ('Open', 'In Progress') AND p.[status] <> x.NewStatus;
END;
GO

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

--Member 02: Adithi Arundi
-- Calculate freelancer ratings UDF 02
GO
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

    CASE
        WHEN a.status IN ('Assigned', 'In Progress')
        THEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), a.endDate)
    END AS DaysRemaining

FROM dbo.PROPOSAL pr
JOIN dbo.PROJECT p
    ON p.projectID = pr.projectID
JOIN dbo.[USER] cu
    ON cu.UserID = p.clientID
JOIN dbo.FREELANCER f
    ON f.UserID = pr.UserID
JOIN dbo.[USER] fu
    ON fu.UserID = pr.UserID
LEFT JOIN dbo.ASSIGNMENT a
    ON a.proposalID = pr.proposalID;

GO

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

-- Member 02 : stored procedure (Create/register a project.)
CREATE OR ALTER PROCEDURE sp_CreateProject
    @ClientID INT,                  --parameters
    @Title VARCHAR(5000),
    @Description VARCHAR(4000),
    @Deadline DATE,
    @Budget DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether the client exists
    IF NOT EXISTS
    (
        SELECT 1
        FROM CLIENT
        WHERE UserID = @ClientID
    )
    BEGIN
        PRINT 'Error: Client does not exist.';
        RETURN;
    END;

    -- Check project title
    IF @Title IS NULL OR LTRIM(RTRIM(@Title)) = ''
    BEGIN
        PRINT 'Error: Project title is required.';
        RETURN;
    END;

    -- Check project description
    IF @Description IS NULL OR LTRIM(RTRIM(@Description)) = ''
    BEGIN
        PRINT 'Error: Project description is required.';
        RETURN;
    END;

    -- Check budget
    IF @Budget < 0
    BEGIN
        PRINT 'Error: Budget cannot be negative.';
        RETURN;
    END;

    -- Check deadline
    IF @Deadline < CAST(GETDATE() AS DATE)
    BEGIN
        PRINT 'Error: Deadline cannot be in the past.';
        RETURN;
    END;

    -- Insert the new project
    INSERT INTO PROJECT
    (
        clientID,
        description,
        postDate,
        title,
        deadline,
        budget,
        status
    )
    VALUES
    (
        @ClientID,
        @Description,
        GETDATE(),
        @Title,
        @Deadline,
        @Budget,
        'Open'
    );

    -- Display the newly created project ID
    SELECT
        SCOPE_IDENTITY() AS NewProjectID,
        'Project successfully created!' AS Message;
END;
GO

EXEC sp_CreateProject
    @ClientID = 1,
    @Title = 'AI Resume Screening System',
    @Description = 'Develop an AI system to analyse and rank job applications.',
    @Deadline = '2027-05-30',
    @Budget = 850000;

-- MEMBER 04: STORED PROCEDURE 1
-- Get all payments for a particular project

GO
CREATE OR ALTER PROCEDURE dbo.usp_GetProjectPayments
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM PROJECT WHERE projectID = @ProjectID)
        THROW 50301, 'Project does not exist.', 1;

    SELECT
        p.paymentID,
        pr.projectID,
        a.assignmentID,
        pr.UserID AS freelancerID,
        CONCAT(u.Fname, ' ', u.Lname) AS freelancerName,
        p.amount,
        p.[status],
        p.[date],
        p.[method],
        a.agreedAmount,
        a.amountPaid,
        a.outstandingAmount
    FROM PAYMENT p
    JOIN ASSIGNMENT a ON a.assignmentID = p.assignmentID
    JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
    JOIN [USER] u ON u.UserID = pr.UserID
    WHERE pr.projectID = @ProjectID
    ORDER BY p.[date], p.paymentID;
END;
GO

-- MEMBER 04: STORED PROCEDURE 2
-- Add a new project tracking update

CREATE OR ALTER PROCEDURE dbo.usp_UpdateProjectTracking
    @ProjectID INT,
    @ProjectStatus VARCHAR(30),
    @ProgressPercentage INT,
    @Description VARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether the project exists
    IF NOT EXISTS
    (
        SELECT 1
        FROM PROJECT
        WHERE projectID = @ProjectID
    )
    BEGIN
        ;THROW 50001, 'Project does not exist.', 1;
    END;

    -- Validate project status
    IF @ProjectStatus NOT IN
       ('Open', 'In Progress', 'Completed', 'Canceled')
    BEGIN
        ;THROW 50002, 'Invalid project status.', 1;
    END;

    -- Validate progress percentage
    IF @ProgressPercentage < 0 OR @ProgressPercentage > 100
    BEGIN
        ;THROW 50003, 'Progress must be between 0 and 100.', 1;
    END;
        -- Insert tracking update
    INSERT INTO PROJECT_TRACKING
    (
        projectID,
        projectStatus,
        progressPercentage,
        statusDescription
    )
    VALUES
    (
        @ProjectID,
        @ProjectStatus,
        @ProgressPercentage,
        @Description
    );
END;

-- Member 01:Teesha Udari -  Assign a complaint to an admin 
GO
CREATE OR ALTER PROCEDURE dbo.usp_AssignComplaint
    @ComplaintID INT,
    @AdminUserID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Status VARCHAR(20), @Raiser INT;

    SELECT @Status = Status, @Raiser = UserID
    FROM COMPLAINT WHERE complaintID = @ComplaintID;

    IF @Status IS NULL
        THROW 50101, 'Complaint does not exist.', 1;

    IF @Status NOT IN ('Open', 'In Review')
        THROW 50102, 'Only Open or In Review complaints can be assigned.', 1;

    IF NOT EXISTS (SELECT 1 FROM ADMIN a JOIN [USER] u ON u.UserID = a.UserID
                   WHERE a.UserID = @AdminUserID AND u.Account_Status = 'Active')
        THROW 50103, 'Admin does not exist or is not active.', 1;

    IF @AdminUserID = @Raiser
        THROW 50104, 'An admin cannot handle their own complaint.', 1;

    UPDATE COMPLAINT
    SET AdminUserID = @AdminUserID,
        Status = 'In Review'
    WHERE complaintID = @ComplaintID
      AND Status IN ('Open', 'In Review');

    SELECT complaintID, UserID, AdminUserID, Status
    FROM COMPLAINT WHERE complaintID = @ComplaintID;
END;
GO

-- Member 02:Adithi Arundi -  Resolve or reject a complaint 
CREATE OR ALTER PROCEDURE dbo.usp_ResolveComplaint
    @ComplaintID INT,
    @AdminUserID INT,
    @Outcome VARCHAR(20)          
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Status VARCHAR(20), @Handler INT;

    IF @Outcome NOT IN ('Resolved', 'Rejected')
        THROW 50111, 'Outcome must be Resolved or Rejected.', 1;

    SELECT @Status = Status, @Handler = AdminUserID
    FROM COMPLAINT WHERE complaintID = @ComplaintID;

    IF @Status IS NULL
        THROW 50112, 'Complaint does not exist.', 1;

    IF @Status <> 'In Review'
        THROW 50113, 'Only complaints that are In Review can be resolved or rejected.', 1;

    IF @AdminUserID <> @Handler
       AND NOT EXISTS (SELECT 1 FROM ADMIN WHERE UserID = @AdminUserID AND Access_level = 'Full')
        THROW 50114, 'Only the assigned admin or a Full-access admin can close this complaint.', 1;

    UPDATE COMPLAINT
    SET Status = @Outcome,
        AdminUserID = @AdminUserID
    WHERE complaintID = @ComplaintID
      AND Status = 'In Review';

    SELECT complaintID, UserID, AdminUserID, Status
    FROM COMPLAINT WHERE complaintID = @ComplaintID;
END;
GO

--Member 01: Teesha Udari - Accepting a proposal for assignment
CREATE OR ALTER PROCEDURE dbo.usp_AcceptProposal
    @ProposalID INT, @ClientID INT, @StartDate DATE, @EndDate DATE, @AgreedAmount DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @ProjectID INT, @PStatus VARCHAR(100), @FreelancerID INT,
            @ProjectStatus VARCHAR(50), @Budget DECIMAL(12,2), @OwnerID INT;

    SELECT @ProjectID = pr.projectID, @PStatus = pr.[status], @FreelancerID = pr.UserID,
           @ProjectStatus = p.[status], @Budget = p.budget, @OwnerID = p.clientID
    FROM PROPOSAL pr JOIN PROJECT p ON p.projectID = pr.projectID
    WHERE pr.proposalID = @ProposalID;

    IF @ProjectID IS NULL THROW 50501,'Proposal does not exist.', 1;
    IF @OwnerID <> @ClientID THROW 50502,'Only the client who posted the project can accept its proposals.', 1;
    IF @PStatus <> 'Pending' THROW 50503, 'Only Pending proposals can be accepted.', 1;
    IF @ProjectStatus NOT IN ('Open', 'In Progress') THROW 50504,'The project is no longer taking freelancers.', 1;
    IF @EndDate < @StartDate THROW 50505, 'End date cannot be before the start date.', 1;
    IF @AgreedAmount IS NULL OR @AgreedAmount <= 0 THROW 50506, 'Agreed amount must be greater than zero.', 1;
    IF NOT EXISTS (SELECT 1 FROM [USER] WHERE UserID = @FreelancerID AND Account_Status = 'Active')
        THROW 50507, 'The freelancer account is not active.', 1;
    IF (SELECT ISNULL(SUM(a.agreedAmount), 0) FROM ASSIGNMENT a JOIN PROPOSAL x ON x.proposalID = a.proposalID
        WHERE x.projectID = @ProjectID AND a.[status] <> 'Canceled') + @AgreedAmount > @Budget
        THROW 50508, 'Total agreed amounts would exceed the project budget.', 1;

    BEGIN TRANSACTION;
        UPDATE PROPOSAL SET [status] = 'Accepted' WHERE proposalID = @ProposalID;
        INSERT INTO ASSIGNMENT (proposalID, startDate, endDate, [status], agreedAmount, amountPaid, outstandingAmount)
        VALUES (@ProposalID, @StartDate, @EndDate, 'Assigned', @AgreedAmount, 0, @AgreedAmount);
    COMMIT TRANSACTION;

    SELECT a.assignmentID, a.proposalID, a.[status] AS AssignmentStatus, a.agreedAmount, p.[status] AS ProjectStatus
    FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID = a.proposalID JOIN PROJECT p ON p.projectID = pr.projectID
    WHERE a.proposalID = @ProposalID;
END;

-- Member 02: Adithi Arundi - Rejecting a proposal
GO
CREATE OR ALTER PROCEDURE dbo.usp_RejectProposal 
    @ProposalID INT, 
    @ClientID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM PROPOSAL pr JOIN PROJECT p ON p.projectID = pr.projectID
                   WHERE pr.proposalID = @ProposalID AND p.clientID = @ClientID)
        THROW 50511, 'Proposal not found for this client.', 1;
    IF NOT EXISTS (SELECT 1 FROM PROPOSAL WHERE proposalID = @ProposalID AND [status] = 'Pending')
        THROW 50512, 'Only Pending proposals can be rejected.', 1;
    UPDATE PROPOSAL SET [status] = 'Rejected' WHERE proposalID = @ProposalID;
    SELECT proposalID,[status] FROM PROPOSAL WHERE proposalID = @ProposalID;
END;

--Member 03: Mewni Kulathunga - Record payments
GO
CREATE OR ALTER PROCEDURE dbo.usp_RecordPayment
    @AssignmentID INT, 
    @Amount DECIMAL(12,2), 
    @Method VARCHAR(50), 
    @Status VARCHAR(30) = 'Pending'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @AStatus VARCHAR(100);
    SELECT @AStatus = [status] FROM ASSIGNMENT WHERE assignmentID = @AssignmentID;
    IF @AStatus IS NULL THROW 50901,'Assignment does not exist.', 1;
    IF @AStatus = 'Canceled' THROW 50902,'Payments cannot be recorded for a canceled assignment.', 1;
    IF @Amount IS NULL OR @Amount <= 0 THROW 50903,'Amount must be greater than zero.', 1;

    INSERT INTO PAYMENT (assignmentID, amount, [status], [date], [method])
    VALUES (@AssignmentID, @Amount, @Status, GETDATE(), @Method);  

    SELECT SCOPE_IDENTITY() AS NewPaymentID, agreedAmount, amountPaid, outstandingAmount
    FROM ASSIGNMENT WHERE assignmentID = @AssignmentID;
END;

--Member 04: Chavini Dinisha - Finding freelancers for projects
GO
CREATE OR ALTER PROCEDURE dbo.usp_FindFreelancersForProject 
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM PROJECT WHERE projectID = @ProjectID)
        THROW 50911, 'Project does not exist.', 1;
    SELECT f.UserID AS FreelancerID, CONCAT(u.Fname, ' ', u.Lname) AS FreelancerName, f.hourly_rate,
           COUNT(DISTINCT ps.skillID) AS MatchedSkills,
           (SELECT COUNT(*) FROM PROJECT_AISKILL WHERE projectID = @ProjectID) AS RequiredSkills,
           dbo.fn_AverageFreelancerRating(f.UserID) AS AverageRating
    FROM FREELANCER f
    JOIN [USER] u ON u.UserID = f.UserID AND u.Account_Status = 'Active'
    JOIN FREELANCER_AISKILL fs ON fs.freelancerUserID = f.UserID
    JOIN PROJECT_AISKILL ps ON ps.skillID = fs.skillID AND ps.projectID = @ProjectID
    GROUP BY f.UserID, u.Fname, u.Lname, f.hourly_rate
    ORDER BY MatchedSkills DESC, AverageRating DESC;
END;

-- Member 02: Adithi Arundi - Revenue reports
GO
CREATE OR ALTER PROCEDURE dbo.usp_RevenueReport 
    @FromDate DATE = NULL, 
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT YEAR(p.[date]) AS PaymentYear, MONTH(p.[date]) AS PaymentMonth, p.[method] AS PaymentMethod,
           COUNT(*) AS PaymentCount, SUM(p.amount) AS TotalReceived,
           SUM(dbo.fn_CalculatePlatformFee(p.amount, 10.00)) AS PlatformFee
    FROM PAYMENT p
    WHERE p.[status] = 'Completed'
      AND (@FromDate IS NULL OR p.[date] >= @FromDate)
      AND (@ToDate IS NULL OR p.[date] < DATEADD(DAY, 1, @ToDate))
    GROUP BY YEAR(p.[date]), MONTH(p.[date]), p.[method]
    ORDER BY PaymentYear, PaymentMonth, PaymentMethod;
END;
GO