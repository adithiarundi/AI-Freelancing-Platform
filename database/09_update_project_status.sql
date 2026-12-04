BEGIN TRANSACTION;

-- 1. Remove the old status CHECK constraint
ALTER TABLE PROJECT
DROP CONSTRAINT CK__PROJECT__status__03F0984C;

-- 2. Add the corrected status CHECK constraint
ALTER TABLE PROJECT
ADD CONSTRAINT CK_PROJECT_Status
CHECK (status IN ('Open', 'In Progress', 'Completed', 'Canceled'));

-- 3. Remove the old status DEFAULT constraint
ALTER TABLE PROJECT
DROP CONSTRAINT DF__PROJECT__status__01142BA1;

-- 4. Add the corrected default value
ALTER TABLE PROJECT
ADD CONSTRAINT DF_PROJECT_Status
DEFAULT 'Open' FOR status;

COMMIT TRANSACTION;

