
CREATE DATABASE CampusFind;
GO

USE CampusFind;
GO

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO Categories (CategoryName) VALUES
('Electronics'),
('Documents'),
('Books & Notes'),
('Accessories'),
('Wallet & Money'),
('Keys'),
('Clothing'),
('Other');

CREATE TABLE Items (
    ItemID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    CategoryID INT NOT NULL,
    ItemName VARCHAR(150) NOT NULL,
    ItemType VARCHAR(10) CHECK (ItemType IN ('lost','found')),
    Description VARCHAR(MAX),
    Location VARCHAR(255) NOT NULL,
    ItemDate DATE NOT NULL,
    ContactNumber VARCHAR(15) NOT NULL,
    Status VARCHAR(20) DEFAULT 'active',
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE ItemImages (
    ImageID INT IDENTITY(1,1) PRIMARY KEY,
    ItemID INT NOT NULL,
    ImagePath VARCHAR(500) NOT NULL,
    FOREIGN KEY (ItemID) REFERENCES Items(ItemID) ON DELETE CASCADE
);

CREATE TABLE Claims (
    ClaimID INT IDENTITY(1,1) PRIMARY KEY,
    ItemID INT NOT NULL,
    ClaimantID INT NOT NULL,
    ClaimMessage VARCHAR(MAX),
    ClaimStatus VARCHAR(20) DEFAULT 'pending',
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ItemID) REFERENCES Items(ItemID),
    FOREIGN KEY (ClaimantID) REFERENCES Users(UserID)
);
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';



USE master;
GO

CREATE LOGIN campusfind_user
WITH PASSWORD = 'CampusFind@2026';
GO

USE CampusFind;
GO

CREATE USER campusfind_user
FOR LOGIN campusfind_user;
GO

ALTER ROLE db_datareader
ADD MEMBER campusfind_user;
GO

ALTER ROLE db_datawriter
ADD MEMBER campusfind_user;
GO

USE CampusFind;
SELECT TOP 1 * FROM Users;


USE CampusFind;

SELECT
    UserID,
    FullName,
    Email,
    LEN(PasswordHash) AS HashLength,
    LEFT(PasswordHash, 7) AS HashType
FROM Users;

USE CampusFind;

SELECT COUNT(*) AS TotalUsers
FROM Users;

SELECT * FROM Users;

USE CampusFind;
SELECT * FROM Users;

USE CampusFind;
SELECT * FROM dbo.Users;





SELECT
    ItemID,
    ImagePath
FROM ItemImages
ORDER BY ImageID DESC;

USE CampusFind;

SELECT
    I.ItemID,
    I.ItemName,
    I.ItemType,
    II.ImagePath
FROM Items I
LEFT JOIN ItemImages II
    ON I.ItemID = II.ItemID
ORDER BY I.ItemID DESC;



USE CampusFind;
DELETE FROM ItemImages;

DELETE FROM Items;

DBCC CHECKIDENT ('Items', RESEED, 0);

SELECT * FROM Items;
SELECT * FROM ItemImages;



USE CampusFind;

-- Check the Users table
EXEC sp_help 'Users';

-- Check the Items table
EXEC sp_help 'Items';

-- Check the Claims table
EXEC sp_help 'Claims';

-- Check the ItemImages table
EXEC sp_help 'ItemImages';



USE CampusFind;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Users', 'Items', 'Claims', 'ItemImages')
ORDER BY TABLE_NAME, ORDINAL_POSITION;





USE CampusFind;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- 1. Add roles to Users
    IF COL_LENGTH('Users', 'Role') IS NULL
    BEGIN
        ALTER TABLE Users
        ADD Role VARCHAR(20) NOT NULL
            CONSTRAINT DF_Users_Role DEFAULT ('student');
    END;

    -- 2. Add admin review fields to Claims
    IF COL_LENGTH('Claims', 'IsDisputed') IS NULL
    BEGIN
        ALTER TABLE Claims
        ADD IsDisputed BIT NOT NULL
            CONSTRAINT DF_Claims_IsDisputed DEFAULT (0);
    END;

    IF COL_LENGTH('Claims', 'AdminDecision') IS NULL
    BEGIN
        ALTER TABLE Claims
        ADD AdminDecision VARCHAR(20) NULL;
    END;

    IF COL_LENGTH('Claims', 'AdminNotes') IS NULL
    BEGIN
        ALTER TABLE Claims
        ADD AdminNotes VARCHAR(MAX) NULL;
    END;

    IF COL_LENGTH('Claims', 'ReviewedByAdminID') IS NULL
    BEGIN
        ALTER TABLE Claims
        ADD ReviewedByAdminID INT NULL;
    END;

    IF COL_LENGTH('Claims', 'AdminReviewedAt') IS NULL
    BEGIN
        ALTER TABLE Claims
        ADD AdminReviewedAt DATETIME NULL;
    END;

    -- 3. Questions and hidden expected-answer hashes
    IF OBJECT_ID('ItemVerificationQuestions', 'U') IS NULL
    BEGIN
        CREATE TABLE ItemVerificationQuestions (
            VerificationQuestionID INT IDENTITY(1,1) PRIMARY KEY,
            ItemID INT NOT NULL,
            QuestionText VARCHAR(500) NOT NULL,
            AnswerHash VARCHAR(255) NOT NULL,
            CreatedAt DATETIME DEFAULT GETDATE(),

            CONSTRAINT FK_VerificationQuestions_Items
            FOREIGN KEY (ItemID)
            REFERENCES Items(ItemID)
            ON DELETE CASCADE
        );
    END;

    -- 4. Claimant's submitted answers
    IF OBJECT_ID('ClaimVerificationAnswers', 'U') IS NULL
    BEGIN
        CREATE TABLE ClaimVerificationAnswers (
            AnswerID INT IDENTITY(1,1) PRIMARY KEY,
            ClaimID INT NOT NULL,
            VerificationQuestionID INT NOT NULL,
            SubmittedAnswer VARCHAR(1000) NOT NULL,
            IsCorrect BIT NULL,
            CreatedAt DATETIME DEFAULT GETDATE(),

            CONSTRAINT FK_ClaimAnswers_Claims
            FOREIGN KEY (ClaimID)
            REFERENCES Claims(ClaimID)
            ON DELETE CASCADE,

            CONSTRAINT FK_ClaimAnswers_Questions
            FOREIGN KEY (VerificationQuestionID)
            REFERENCES ItemVerificationQuestions(VerificationQuestionID)
        );
    END;

    -- 5. Link admin reviewer to Users
    IF NOT EXISTS (
        SELECT 1
        FROM sys.foreign_keys
        WHERE name = 'FK_Claims_AdminReviewer'
    )
    BEGIN
        ALTER TABLE Claims
        ADD CONSTRAINT FK_Claims_AdminReviewer
        FOREIGN KEY (ReviewedByAdminID)
        REFERENCES Users(UserID);
    END;

    COMMIT TRANSACTION;

    PRINT 'Findr database changes completed successfully.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
------


USE CampusFind;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Users';

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Claims';

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME IN (
    'ItemVerificationQuestions',
    'ClaimVerificationAnswers'
);






USE CampusFind;

SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH,
       IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Users'
  AND COLUMN_NAME = 'Role';

SELECT UserID, FullName, Email, Role
FROM Users;



SELECT ItemID, ItemName, Status
FROM Items
WHERE LOWER(Status) = 'deleted'

USE CampusFind;

UPDATE Users
SET Role = 'admin'
WHERE Email = 'admin@123.com';

SELECT UserID, FullName, Email, Role
FROM Users
WHERE Email = 'admin@123.com';


USE CampusFind;

SELECT
    ClaimID,
    ItemID,
    ClaimantID,
    ClaimStatus,
    IsDisputed,
    AdminDecision
FROM Claims;


USE CampusFind;

SELECT ItemID, ItemName, ItemType, Status, UserID
FROM Items
ORDER BY ItemID DESC;


USE CampusFind;

UPDATE Items
SET Status = 'deleted'
WHERE ItemID = 8
AND UserID = 7;

SELECT ItemID, ItemName, Status
FROM Items
WHERE ItemID = 8;