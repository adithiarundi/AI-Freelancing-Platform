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

SELECT * FROM PROPOSAL;

SELECT * FROM ASSIGNMENT;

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

-- Project 11: a second fully completed project so REVIEW has enough valid (Completed) assignments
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

-- Project 6 (Speech Recognition, client 17)
INSERT INTO REVIEW (assignmentID, reviewerID, rating, comment, reviewDate) VALUES
(3,17,5,'Excellent speech recognition work, delivered ahead of schedule.','2026-10-16'),
(3,18, 5,'Clear requirements and prompt payment. A pleasure to work with.','2026-10-17'),
(4,17,4,'Good transcription clean-up, only minor revisions needed.', '2026-10-26'),
(4,2,4, 'Responsive client and feedback was clear and timely.', '2026-10-27'),
(5,17,5,'Solid ML pipeline and a smooth deployment.','2026-11-05'),
(5, 12, 3,'Scope grew during the project, but the final payment was on time.','2026-11-06');

-- Project 11 (Customer Churn Prediction, client 14)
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
