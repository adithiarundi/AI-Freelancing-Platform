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

--verify the inserted newproject
SELECT *FROM PROJECT
WHERE title = 'AI Resume Screening System';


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

-- Member 01: Assign a complaint to an admin 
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

-- Member 01: Resolve or reject a complaint 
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