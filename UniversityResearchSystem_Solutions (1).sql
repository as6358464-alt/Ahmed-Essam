
USE UniversityResearchSystem;
GO

-- Q1:
SELECT r.Id, r.FirstName, r.LastName, p.Id AS ProjectId, p.Title
FROM Researcher r
LEFT JOIN WorksOn w        ON w.ResearcherId = r.Id
LEFT JOIN ResearchProject p ON p.Id = w.ProjectId;

-- Q2: 
SELECT p.Id, p.Title,
       CONCAT(r.FirstName, ' ', r.LastName) AS LeaderName, r.Email
FROM ResearchProject p
JOIN Researcher r ON r.Id = p.LeaderId
WHERE EXISTS (SELECT 1 FROM Funds f WHERE f.ProjectId = p.Id);

-- Q3: 
SELECT r.Id, r.FirstName, r.LastName, pub.Id AS PubId, pub.Title
FROM Researcher r CROSS JOIN Publication pub;


-- Q4: 
SELECT CONCAT(s.FirstName,' ',s.LastName)  AS Supervisor,
       CONCAT(d.FirstName,' ',d.LastName)  AS Supervised,
       sp.SupervisionStartDate, sp.Role
FROM Supervises sp
JOIN Researcher s ON s.Id = sp.SupervisorId
JOIN Researcher d ON d.Id = sp.SupervisedId;

-- Q5: 
SELECT r.*
FROM Researcher r
WHERE EXISTS (SELECT 1 FROM Publishes pb WHERE pb.ResearcherId = r.Id)
  AND NOT EXISTS (SELECT 1
                  FROM WorksOn w
                  JOIN ResearchProject p ON p.Id = w.ProjectId
                  WHERE w.ResearcherId = r.Id AND p.Status = 'Active');

-- Q6: 
SELECT TOP (5) WITH TIES Id, Title, CitationCount
FROM Publication
ORDER BY CitationCount DESC;

-- Q7: 
SELECT *
FROM Researcher
ORDER BY LastName, Id            
OFFSET 10 ROWS FETCH NEXT 10 ROWS ONLY;


-- Q9: 
SELECT Id, FirstName, LastName, Building, DateOfBirth,
       ROW_NUMBER() OVER (PARTITION BY Building ORDER BY DateOfBirth ASC) AS BuildingIndex
FROM Researcher;

-- Q10:
SELECT Title, Type, CitationCount,
       RANK() OVER (PARTITION BY Type ORDER BY CitationCount DESC) AS CitationRank
FROM Publication;

-- Q11: 
SELECT Id, Title, Status, Budget,
       RANK()       OVER (PARTITION BY Status ORDER BY Budget DESC) AS RankWithGaps,
       DENSE_RANK() OVER (PARTITION BY Status ORDER BY Budget DESC) AS RankNoGaps
FROM ResearchProject;


-- Q12:
SELECT r.Id, CONCAT(r.FirstName,' ',r.LastName) AS FullName,
       COUNT(pb.PublicationId) AS PublicationCount,
       NTILE(4) OVER (ORDER BY COUNT(pb.PublicationId) DESC) AS GroupNo
FROM Researcher r
LEFT JOIN Publishes pb ON pb.ResearcherId = r.Id
GROUP BY r.Id, r.FirstName, r.LastName;

/* Q13: */
SELECT ResearcherId, COUNT(*) AS ProjectCount
FROM WorksOn
GROUP BY ResearcherId
HAVING COUNT(*) > 2;

-- Q15: 
SELECT CONCAT_WS(' ', FirstName, MiddleName, LastName) AS FullName,   -- CONCAT_WS skips NULL
       LOWER(Email) AS Email,
       DATEDIFF(YEAR, DateOfBirth, GETDATE())
         - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, DateOfBirth, GETDATE()), DateOfBirth) > GETDATE()
                THEN 1 ELSE 0 END AS AgeYears
FROM Researcher;

-- Q16:
SELECT Id, Title,
       DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE())) AS DurationDays,
       MONTH(StartDate) AS StartMonth, YEAR(StartDate) AS StartYear
FROM ResearchProject;

-- Q17: 
SELECT * FROM Researcher
WHERE SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email)) = 'university.edu';

-- Q18:
SELECT Id, FirstName, ISNULL(MiddleName,'N/A') AS MiddleName, LastName, Email,
       DateOfBirth, Building, ISNULL(RoomNumber,'N/A') AS RoomNumber
FROM Researcher;

-- Q19: 
SELECT Id, Title, Budget,
       CASE WHEN Budget < 50000 THEN 'Small'
            WHEN Budget BETWEEN 50000 AND 150000 THEN 'Medium'
            ELSE 'Large' END AS BudgetCategory
FROM ResearchProject;

-- Q20:
SELECT CONCAT(r.FirstName,' ',r.LastName) AS LeaderName, SUM(p.Budget) AS TotalBudget
FROM ResearchProject p JOIN Researcher r ON r.Id = p.LeaderId
GROUP BY r.Id, r.FirstName, r.LastName;

-- Q21: 
SELECT Building, COUNT(*) AS ResearcherCount
FROM Researcher GROUP BY Building HAVING COUNT(*) > 3;

-- Q22:
SELECT Type, AVG(CitationCount * 1.0) AS AvgCitations,
       SUM(CitationCount) AS TotalCitations, COUNT(*) AS PublicationCount
FROM Publication GROUP BY Type HAVING AVG(CitationCount * 1.0) > 50;

-- Q23:
SELECT ResearcherId, COUNT(*) AS ProjectCount, SUM(HoursPerWeek) AS TotalHours
FROM WorksOn GROUP BY ResearcherId
HAVING COUNT(*) > 2 AND SUM(HoursPerWeek) > 60;

-- Q24: 
SELECT * FROM ResearchProject
WHERE Budget > (SELECT AVG(Budget) FROM ResearchProject);

-- Q25:
SELECT r.Id, r.FirstName, r.LastName, r.Building
FROM Researcher r
WHERE (SELECT COUNT(*) FROM Publishes p WHERE p.ResearcherId = r.Id) >
      (SELECT AVG(cnt * 1.0)
       FROM (SELECT r2.Id, (SELECT COUNT(*) FROM Publishes p2 WHERE p2.ResearcherId = r2.Id) AS cnt
             FROM Researcher r2 WHERE r2.Building = r.Building) x);

-- Q26: 
SELECT r.* FROM Researcher r
WHERE EXISTS (SELECT 1 FROM Supervises s WHERE s.SupervisorId = r.Id);

-- Q27: 
SELECT p.Id, p.Title,
       (SELECT COUNT(*) FROM WorksOn w WHERE w.ProjectId = p.Id) AS ResearcherCount
FROM ResearchProject p;

-- Q28: 
SELECT MAX(Budget) AS SecondHighestBudget
FROM ResearchProject
WHERE Budget < (SELECT MAX(Budget) FROM ResearchProject);

-- Q29:
SELECT Email AS [Contact Information] FROM Researcher
UNION
SELECT AgencyName FROM ProjectFundingAgency
UNION
SELECT FundingAgency FROM Grants;   

-- Q30: 
SELECT ResearcherId FROM WorksOn
EXCEPT
SELECT ResearcherId FROM Publishes;

-- Q31:
SELECT SupervisorId AS ResearcherId FROM Supervises
INTERSECT
SELECT LeaderId FROM ResearchProject;

-- Q32:
WITH TotalHours AS (
    SELECT ResearcherId, SUM(HoursPerWeek) AS Hours
    FROM WorksOn GROUP BY ResearcherId)
SELECT r.Id, r.FirstName, r.LastName, t.Hours
FROM TotalHours t JOIN Researcher r ON r.Id = t.ResearcherId
WHERE t.Hours > 40;

-- Q33: 
WITH LeaderBudget AS (
    SELECT LeaderId, SUM(Budget) AS TotalBudget
    FROM ResearchProject GROUP BY LeaderId),
PubCount AS (
    SELECT ResearcherId, COUNT(*) AS Pubs
    FROM Publishes GROUP BY ResearcherId)
SELECT r.Id, r.FirstName, r.LastName, b.TotalBudget, p.Pubs
FROM LeaderBudget b
JOIN PubCount p  ON p.ResearcherId = b.LeaderId
JOIN Researcher r ON r.Id = b.LeaderId
WHERE b.TotalBudget > 100000 AND p.Pubs >= 3;
GO

-- Q34:
CREATE OR ALTER FUNCTION dbo.CalculateProjectDuration (@ProjectId VARCHAR(10))
RETURNS INT
AS
BEGIN
    DECLARE @Days INT;
    SELECT @Days = DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE()))
    FROM ResearchProject WHERE Id = @ProjectId;
    RETURN @Days;
END;
GO
-- Q35:
CREATE OR ALTER FUNCTION dbo.GetResearcherProjects (@ResearcherId VARCHAR(10))
RETURNS TABLE
AS RETURN
(
    SELECT p.Title AS ProjectTitle, w.Role, w.HoursPerWeek
    FROM WorksOn w JOIN ResearchProject p ON p.Id = w.ProjectId
    WHERE w.ResearcherId = @ResearcherId
);
GO
-- Q36:
CREATE OR ALTER FUNCTION dbo.GetResearcherStatistics (@ResearcherId VARCHAR(10))
RETURNS @Result TABLE
(
    ResearcherId VARCHAR(10), TotalProjects INT, TotalPublications INT,
    TotalHoursPerWeek INT, AverageCitationsPerPublication DECIMAL(10,2)
)
AS
BEGIN
    DECLARE @Projects INT, @Pubs INT, @Hours INT, @AvgCit DECIMAL(10,2);
    SELECT @Projects = COUNT(*), @Hours = ISNULL(SUM(HoursPerWeek),0)
    FROM WorksOn WHERE ResearcherId = @ResearcherId;
    SELECT @Pubs = COUNT(*), @AvgCit = ISNULL(AVG(p.CitationCount * 1.0),0)
    FROM Publishes pb JOIN Publication p ON p.Id = pb.PublicationId
    WHERE pb.ResearcherId = @ResearcherId;
    INSERT @Result VALUES (@ResearcherId, @Projects, @Pubs, @Hours, @AvgCit);
    RETURN;
END;
GO

-- Q37: 
CREATE NONCLUSTERED INDEX IX_ResearchProject_Status_StartDate
ON ResearchProject (Status, StartDate);
GO
row locator changes from RID (heap) to the clustered key. */

-- Q39: 
CREATE NONCLUSTERED INDEX IX_Researcher_Email_Covering
ON Researcher (Email) INCLUDE (FirstName, LastName);
GO

-- Q40: 
CREATE OR ALTER VIEW dbo.ActiveProjectSummary
AS
SELECT p.Id AS ProjectId, p.Title,
       CONCAT(l.FirstName,' ',l.LastName) AS LeaderName,
       COUNT(w.ResearcherId)              AS TeamMembers,
       ISNULL(SUM(w.HoursPerWeek),0)      AS TotalHoursPerWeek,
       p.Budget                           AS TotalBudget
FROM ResearchProject p
JOIN Researcher l ON l.Id = p.LeaderId
LEFT JOIN WorksOn w ON w.ProjectId = p.Id
WHERE p.Status = 'Active'
GROUP BY p.Id, p.Title, l.FirstName, l.LastName, p.Budget;
GO
-- Q41:
CREATE OR ALTER VIEW dbo.ResearcherPublicationStats
WITH SCHEMABINDING
AS
SELECT r.Id AS ResearcherId,
       r.FirstName + N' ' + r.LastName AS FullName,
       COUNT_BIG(*) AS TotalPublications
FROM dbo.Researcher r
JOIN dbo.Publishes pb ON pb.ResearcherId = r.Id
GROUP BY r.Id, r.FirstName, r.LastName;
GO
CREATE UNIQUE CLUSTERED INDEX IX_ResearcherPublicationStats
ON dbo.ResearcherPublicationStats (ResearcherId);
GO

-- Q43
CREATE OR ALTER PROCEDURE dbo.AddResearcherToProject
    @ResearcherId VARCHAR(10), @ProjectId VARCHAR(10),
    @JoinDate DATE, @Role VARCHAR(50), @HoursPerWeek INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Researcher WHERE Id = @ResearcherId)
           OR NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId)
            RETURN -1;
        IF EXISTS (SELECT 1 FROM WorksOn WHERE ResearcherId = @ResearcherId AND ProjectId = @ProjectId)
            RETURN -1;
        INSERT INTO WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
        VALUES (@ResearcherId, @ProjectId, @JoinDate, @Role, @HoursPerWeek);
        RETURN 0;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH
END;
GO
-- Q44
CREATE OR ALTER PROCEDURE dbo.UpdateProjectStatus @ProjectId VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId AND Status = 'Pending')
            THROW 50001, 'Project not found or not in Pending status.', 1;
        IF NOT EXISTS (SELECT 1 FROM WorksOn WHERE ProjectId = @ProjectId)
            THROW 50002, 'Project has no researcher assigned.', 1;
        IF NOT EXISTS (SELECT 1 FROM Funds WHERE ProjectId = @ProjectId)
           AND NOT EXISTS (SELECT 1 FROM ProjectFundingAgency WHERE ProjectId = @ProjectId)
            THROW 50003, 'Project has no funding source.', 1;
        UPDATE ResearchProject SET Status = 'Active' WHERE Id = @ProjectId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO
-- Q45: 
CREATE OR ALTER PROCEDURE dbo.GetResearcherSummary
    @ResearcherId VARCHAR(10),
    @TotalProjects INT OUTPUT, @TotalPublications INT OUTPUT, @TotalHoursPerWeek INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @TotalProjects = COUNT(*), @TotalHoursPerWeek = ISNULL(SUM(HoursPerWeek),0)
    FROM WorksOn WHERE ResearcherId = @ResearcherId;
    SELECT @TotalPublications = COUNT(*) FROM Publishes WHERE ResearcherId = @ResearcherId;
END;
GO

-- Q46:
CREATE OR ALTER TRIGGER dbo.trg_WorksOn_LimitProjects
ON WorksOn AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM WorksOn w
               WHERE w.ResearcherId IN (SELECT ResearcherId FROM inserted)
               GROUP BY w.ResearcherId HAVING COUNT(*) > 5)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50010, 'A researcher cannot be assigned to more than 5 projects.', 1;
    END
END;
GO
-- Q47:
CREATE OR ALTER TRIGGER dbo.trg_ResearchProject_AutoComplete
ON ResearchProject AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(EndDate)
        UPDATE p SET Status = 'Completed'
        FROM ResearchProject p JOIN inserted i ON i.Id = p.Id
        WHERE i.EndDate IS NOT NULL AND i.EndDate < CAST(GETDATE() AS DATE)
          AND p.Status <> 'Completed';
END;
GO
INSERT/UPDATE ourselves. (Recursive triggers are OFF by default, so no loop.) */

-- Q48:
IF OBJECT_ID('dbo.GrantsAudit') IS NULL
CREATE TABLE dbo.GrantsAudit (
    AuditId      INT IDENTITY PRIMARY KEY,
    GrantId      VARCHAR(10),
    OldAmount    NUMERIC(7,2),
    NewAmount    NUMERIC(7,2),
    ModifiedBy   NVARCHAR(128) NOT NULL DEFAULT SYSTEM_USER,
    ModifiedDate DATETIME      NOT NULL DEFAULT GETDATE());
GO
CREATE OR ALTER TRIGGER dbo.trg_Grants_AuditUpdates
ON Grants AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO GrantsAudit (GrantId, OldAmount, NewAmount, ModifiedBy, ModifiedDate)
    SELECT d.Id, d.Amount, i.Amount, SYSTEM_USER, GETDATE()
    FROM deleted d JOIN inserted i ON i.Id = d.Id
    WHERE ISNULL(d.Amount,-1) <> ISNULL(i.Amount,-1);
END;
GO

-- Q49
CREATE OR ALTER PROCEDURE dbo.CreateCompleteProject
    @ProjectId VARCHAR(10), @Title VARCHAR(200), @StartDate DATE, @Budget NUMERIC(8,2),
    @LeaderId VARCHAR(10), @GrantId VARCHAR(10), @AllocationAmount NUMERIC(7,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO ResearchProject (Id, Title, StartDate, EndDate, Budget, Status, LeaderId)
        VALUES (@ProjectId, @Title, @StartDate, NULL, @Budget, 'Pending', @LeaderId);

        INSERT INTO WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
        VALUES (@LeaderId, @ProjectId, @StartDate, 'Project Leader', 10);

        INSERT INTO Funds (GrantId, ProjectId, AllocationAmount, AllocationDate)
        VALUES (@GrantId, @ProjectId, @AllocationAmount, CAST(GETDATE() AS DATE));
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Q51
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON SCHEMA::dbo TO ResearchManager;  -- or ALTER ROLE db_owner ADD MEMBER ...
GRANT SELECT, INSERT ON dbo.Researcher  TO ResearchAssistant;
GRANT SELECT, INSERT ON dbo.Publication TO ResearchAssistant;
GRANT SELECT ON dbo.ActiveProjectSummary        TO DataAnalyst;
GRANT SELECT ON dbo.ResearcherPublicationStats  TO DataAnalyst;
DENY  SELECT ON dbo.Researcher TO DataAnalyst;   -- repeat for the other base tables (no direct table access)
-- Q52
REVOKE INSERT, UPDATE ON dbo.Researcher FROM ResearchAssistant;

