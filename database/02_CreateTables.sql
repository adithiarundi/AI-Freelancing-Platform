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
    ,CONSTRAINT CK_CLIENT_org CHECK (client_type = 'Individual' OR (organization_name IS NOT NULL AND LEN(LTRIM(RTRIM(organization_name))) > 0))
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
    CONSTRAINT CK_COMPLAINT_Status CHECK (Status IN ('Open', 'In Review', 'Resolved', 'Rejected'))
);