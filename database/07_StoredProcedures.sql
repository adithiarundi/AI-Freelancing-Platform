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

    SELECT
        paymentID,
        projectID,
        amount,
        [status],
        [date],
        [method]
    FROM PAYMENT
    WHERE projectID = @ProjectID;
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
