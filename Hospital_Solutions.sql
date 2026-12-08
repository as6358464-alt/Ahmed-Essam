/* =====================================================================
   Hospital Database - ASP.NET Course - SQL Solutions (T-SQL / SQL Server)

   Tables used (taken from the backup):
     Wards(Id, Name)
     Patients(Id, Name, DOB, WardId)
     Consultants(Id, Name, Salary)
     Nurses(Number, Name, Address, SupervisedWardId, ServesInWardId,
            ManagerId, Salary)
     PatientExaminations(PatientId, ConsultantId)
     PatientConsultantAssignments(PatientId, ConsultantId)
     DrugAdministrations(NurseId, DrugCode, PatientId, Dosage, [Date], [Time])
     Drugs(Code, Dosage)  /  DrugBrands(DrugCode, Brand)
   ===================================================================== */

USE Hospital;
GO

/* ------------------------- Part 1: JOINs ---------------------------- */

-- Q1: Every patient with the name of their ward
SELECT P.Id, P.Name AS PatientName, W.Name AS WardName
FROM Patients P
INNER JOIN Wards W ON P.WardId = W.Id;

-- Q2: Every drug administration with the patient name and drug code
SELECT P.Name AS PatientName, DA.DrugCode
FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id;

-- Q3: Every patient with the consultant who examined them
SELECT P.Name AS PatientName, C.Name AS ConsultantName
FROM Patients P
INNER JOIN PatientExaminations E ON E.PatientId = P.Id
INNER JOIN Consultants C ON C.Id = E.ConsultantId;

-- Q4: Every patient with their ward, including patients without a ward
SELECT P.Name AS PatientName, W.Name AS WardName
FROM Patients P
LEFT JOIN Wards W ON P.WardId = W.Id;

-- Q5: Every ward with its patients, including wards with no patients
SELECT W.Name AS WardName, P.Name AS PatientName
FROM Wards W
LEFT JOIN Patients P ON P.WardId = W.Id;

-- Q6: Every consultant with the patients they examined,
--     including consultants who have not examined anyone
SELECT C.Name AS ConsultantName, P.Name AS PatientName
FROM Consultants C
LEFT JOIN PatientExaminations E ON E.ConsultantId = C.Id
LEFT JOIN Patients P ON P.Id = E.PatientId;

-- Q7: Every ward with its patients, including wards with no patients
--     (written with RIGHT JOIN)
SELECT W.Name AS WardName, P.Name AS PatientName
FROM Patients P
RIGHT JOIN Wards W ON P.WardId = W.Id;

-- Q8: Every consultant with their patient assignments,
--     including consultants with no assignments
SELECT C.Name AS ConsultantName, P.Name AS AssignedPatient
FROM Consultants C
LEFT JOIN PatientConsultantAssignments A ON A.ConsultantId = C.Id
LEFT JOIN Patients P ON P.Id = A.PatientId;

-- Q9: All patients and all wards (patients without ward + wards without patients)
SELECT P.Name AS PatientName, W.Name AS WardName
FROM Patients P
FULL OUTER JOIN Wards W ON P.WardId = W.Id;

-- Q10: All consultants and all assignments
--      (consultants without assignments + assignments without consultants)
SELECT C.Name AS ConsultantName, A.PatientId, A.ConsultantId
FROM Consultants C
FULL OUTER JOIN PatientConsultantAssignments A ON A.ConsultantId = C.Id;

/* ---------------------- Part 2: Self JOIN (Nurses) ------------------- */

-- Q11: Every nurse with the name of their manager (nurses with no manager included)
SELECT N.Name AS NurseName, M.Name AS ManagerName
FROM Nurses N
LEFT JOIN Nurses M ON N.ManagerId = M.Number;

-- Q12: Only nurses who have a manager
SELECT N.Name AS NurseName, M.Name AS ManagerName
FROM Nurses N
INNER JOIN Nurses M ON N.ManagerId = M.Number;

-- Q13: Every manager with the nurses they manage
SELECT M.Name AS ManagerName, N.Name AS NurseName
FROM Nurses M
INNER JOIN Nurses N ON N.ManagerId = M.Number
ORDER BY M.Name, N.Name;

/* --------------------------- CROSS JOIN ------------------------------ */

-- Q14: Every combination of patients and consultants
SELECT P.Name AS PatientName, C.Name AS ConsultantName
FROM Patients P
CROSS JOIN Consultants C;

-- Q15: Every combination of wards and consultants
SELECT W.Name AS WardName, C.Name AS ConsultantName
FROM Wards W
CROSS JOIN Consultants C;

/* ------------------------ Multi-table JOINs -------------------------- */

-- Q16: Patient name, ward, and consultant who examined the patient
SELECT P.Name AS PatientName, W.Name AS WardName, C.Name AS ConsultantName
FROM Patients P
INNER JOIN Wards W ON W.Id = P.WardId
INNER JOIN PatientExaminations E ON E.PatientId = P.Id
INNER JOIN Consultants C ON C.Id = E.ConsultantId;

-- Q17: Patient name, the nurse who administered the drug, and the drug code
SELECT P.Name AS PatientName, N.Name AS NurseName, DA.DrugCode
FROM DrugAdministrations DA
INNER JOIN Patients P ON P.Id = DA.PatientId
INNER JOIN Nurses N ON N.Number = DA.NurseId;

-- Q18: Patient, their ward, the nurse who administered the drug, and the dosage
SELECT P.Name AS PatientName, W.Name AS WardName,
       N.Name AS NurseName, DA.Dosage
FROM DrugAdministrations DA
INNER JOIN Patients P ON P.Id = DA.PatientId
INNER JOIN Wards W ON W.Id = P.WardId
INNER JOIN Nurses N ON N.Number = DA.NurseId;

-- Q19: Patient, consultant, and ward for every patient examined by a consultant
SELECT P.Name AS PatientName, C.Name AS ConsultantName, W.Name AS WardName
FROM PatientExaminations E
INNER JOIN Patients P ON P.Id = E.PatientId
INNER JOIN Consultants C ON C.Id = E.ConsultantId
LEFT JOIN Wards W ON W.Id = P.WardId;   -- LEFT so examined patients without a ward still appear

-- Q20: Patient, nurse, drug code, dosage, administration date and time
SELECT P.Name AS PatientName, N.Name AS NurseName, DA.DrugCode,
       DA.Dosage, DA.[Date] AS AdministrationDate, DA.[Time] AS AdministrationTime
FROM DrugAdministrations DA
INNER JOIN Patients P ON P.Id = DA.PatientId
INNER JOIN Nurses N ON N.Number = DA.NurseId;

/* ----------------------- Part 3: Window functions -------------------- */

-- Q21: ROW_NUMBER by salary, highest first
SELECT ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNum,
       Name, Salary
FROM Consultants;

-- Q22: ROW_NUMBER by salary, lowest first
SELECT ROW_NUMBER() OVER (ORDER BY Salary ASC) AS RowNum,
       Name, Salary
FROM Consultants;

-- Q23: ROW_NUMBER by salary; ties broken alphabetically by name
SELECT ROW_NUMBER() OVER (ORDER BY Salary DESC, Name ASC) AS RowNum,
       Name, Salary
FROM Consultants;

-- Q24: RANK by salary, highest = 1
SELECT Name, Salary,
       RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
FROM Consultants;

-- Q25: RANK by salary from lowest to highest
SELECT Name, Salary,
       RANK() OVER (ORDER BY Salary ASC) AS SalaryRank
FROM Consultants;

-- Q26: Salary rank, result sorted from highest salary to lowest
SELECT Name, Salary,
       RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
FROM Consultants
ORDER BY Salary DESC;

-- Q27: DENSE_RANK by salary, highest = 1
SELECT Name, Salary,
       DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Consultants;

-- Q28: Salary and dense rank, sorted highest to lowest
SELECT Salary,
       DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Consultants
ORDER BY Salary DESC;

-- Q29: Compare RANK and DENSE_RANK (ties handling)
SELECT Name, Salary,
       RANK()       OVER (ORDER BY Salary DESC) AS SalaryRank,
       DENSE_RANK() OVER (ORDER BY Salary DESC) AS SalaryDenseRank
FROM Consultants
ORDER BY Salary DESC;

-- Q30: Two salary groups, highest-paid in group 1
SELECT Name, Salary,
       NTILE(2) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants;

-- Q31: Three approximately equal salary groups
SELECT Name, Salary,
       NTILE(3) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants;

-- Q32: Four salary groups, highest-paid group first
SELECT Name, Salary,
       NTILE(4) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants
ORDER BY SalaryGroup, Salary DESC;

/* ------------- PARTITION BY: nurses within each ward ----------------- */
-- A nurse's ward = the ward they serve in (ServesInWardId)

-- Q33: Rank nurses by salary within each ward (restarts at 1 per ward)
SELECT ServesInWardId AS WardId, Name, Salary,
       RANK() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS SalaryRank
FROM Nurses;

-- Q34: Unique row number for nurses by salary within each ward
SELECT ServesInWardId AS WardId, Name, Salary,
       ROW_NUMBER() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS RowNum
FROM Nurses;

-- Q35: Dense salary rank for nurses within each ward (ties share a rank)
SELECT ServesInWardId AS WardId, Name, Salary,
       DENSE_RANK() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS DenseSalaryRank
FROM Nurses;

-- Q36: Divide the nurses of each ward into two salary groups
SELECT ServesInWardId AS WardId, Name, Salary,
       NTILE(2) OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS SalaryGroup
FROM Nurses;

-- Q37: Every nurse with their ward and salary rank within that ward
SELECT N.Name AS NurseName, W.Name AS WardName, N.Salary,
       RANK() OVER (PARTITION BY N.ServesInWardId ORDER BY N.Salary DESC) AS SalaryRank
FROM Nurses N
INNER JOIN Wards W ON W.Id = N.ServesInWardId;

/* ---------------- Window functions combined with JOINs --------------- */

-- Q38: Every patient, their ward, and the salary rank (among ALL consultants)
--      of the consultant who examined them.
--      The ranking is computed first in a CTE so it covers every consultant,
--      not only those who examined patients.
WITH ConsultantRank AS (
    SELECT Id, Name, Salary,
           RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
    FROM Consultants
)
SELECT P.Name AS PatientName, W.Name AS WardName,
       CR.Name AS ConsultantName, CR.Salary, CR.SalaryRank
FROM Patients P
LEFT JOIN Wards W ON W.Id = P.WardId
INNER JOIN PatientExaminations E ON E.PatientId = P.Id
INNER JOIN ConsultantRank CR ON CR.Id = E.ConsultantId;

-- Q39: Every patient, the nurse who administered the medication, the dosage,
--      and the nurse's salary rank within their ward
WITH NurseRank AS (
    SELECT Number, Name, ServesInWardId, Salary,
           RANK() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS SalaryRank
    FROM Nurses
)
SELECT P.Name AS PatientName, NR.Name AS NurseName, DA.Dosage,
       NR.Salary, NR.SalaryRank
FROM DrugAdministrations DA
INNER JOIN Patients P ON P.Id = DA.PatientId
INNER JOIN NurseRank NR ON NR.Number = DA.NurseId;
