
--.1 Easy - 7 Questions 
--NileCult Dairy Factory - Supply Chain SQL Capstone 
--1. Supplier Shortlist 
--Return Active Dairy Farm suppliers from Beheira, Sharqia, or Dakahlia with QualityRating >= 4.30. Display 
--SupplierCode, SupplierName, Governorate, LeadTimeDays, QualityRating. Show the highest rating first.--
 SELECT 
	SupplierCode, SupplierName, Governorate, LeadTimeDays, QualityRating
FROM 
	Suppliers 
WHERE 
	Status = 'Active'
AND 
	SupplierType = 'Dairy Farm'
AND
	Governorate IN ('Beheira', 'Sharqia',' Dakahlia')
AND 
	QualityRating >= 4.30 
ORDER BY 
	QualityRating DESC;
--------------------------------------------------------------------------------------------------------------
--2. Sensitive Materials 
--Return Active materials stored as Chilled or Frozen with ShelfLifeDays <= 180. Display MaterialCode, MaterialName, 
--MaterialCategory, StorageType, ShelfLifeDays, StandardCost. Sort by the shortest shelf life first. 
SELECT 
	MaterialCode, MaterialName, 
	MaterialCategory, StorageType,
	ShelfLifeDays, StandardCost
FROM 
	Materials
WHERE 
	Status = 'Active'
AND
	StorageType IN ('Chilled','Frozen')
AND 
	ShelfLifeDays <= 180
ORDER BY 
	ShelfLifeDays ASC;
	--------------------------------------------------------------------------------------------------------------
--	3. Pack Portfolio 
--Return Active products with PackSizeG equal to 170 or 400. Display ProductCode, ProductName, ProductFamily, 
--Flavor, PackSizeG, UnitsPerCase, ShelfLifeDays. Sort by PackSizeG then ProductName.
SELECT 
ProductCode, ProductName, ProductFamily, 
Flavor, PackSizeG, UnitsPerCase, ShelfLifeDays
FROM 
	Products
WHERE 
	Status = 'Active'
AND 
	PackSizeG IN (170,400)
ORDER BY 
	PackSizeG, ProductName;
	--------------------------------------------------------------------------------------------------------------
--	4. Q2 Purchase Orders 
--Return purchase orders placed from 2026-04-01 up to but not including 2026-07-01 where POStatus is Closed or 
--Partial. Join Suppliers and display PONumber, PODate, ExpectedDate, SupplierName, SupplierType, POStatus, 
--Currency, FreightCost. Show the newest orders first. 
SELECT 
	  PO.PONumber, PO.PODate, PO.ExpectedDate, S.SupplierName, S.SupplierType, PO.POStatus, 
PO.Currency, PO.FreightCost
FROM 
	PurchaseOrders PO
JOIN 
	Suppliers s ON s.SupplierID = PO.SupplierID 
WHERE 
	PO.PODate >= '2026-04-01' AND PO.PODate < '2026-07-01'
AND
	PO.POStatus IN ('Closed','Partial')
ORDER BY 
	PO.PODate DESC , PO.PONumber DESC;
	--------------------------------------------------------------------------------------------------------------
--	5. Largest Purchase Lines 
--Calculate LineValue = OrderedQty * UnitCost. Return the 20 purchase order lines with the highest LineValue together 
--with PONumber, MaterialName, OrderedQty, UnitCost, LineValue.
SELECT
	PONumber, MaterialName, OrderedQty, UnitCost, 
	OrderedQty * UnitCost AS LineValue
FROM
	PurchaseOrderLines POL
JOIN 
	PurchaseOrders PO ON PO.POID = POL.POID
JOIN 
	Materials M ON M.MaterialID = POL.MaterialID
ORDER BY 
	LineValue DESC ;
	--------------------------------------------------------------------------------------------------------------
--	6. August Batch Yield 
--For Released batches produced in August 2026, calculate YieldPct = ActualQtyKg * 100.0 / PlannedQtyKg and 
--RejectRatePct = RejectQtyKg * 100.0 / ActualQtyKg. Display BatchCode, ProductName, LineCode, PlannedQtyKg, 
--ActualQtyKg, RejectQtyKg, YieldPct, RejectRatePct. Show the highest YieldPct first. 
SELECT 
	BatchCode, ProductName, LineCode, PlannedQtyKg, 
ActualQtyKg, RejectQtyKg,
ActualQtyKg * 100.0 / PlannedQtyKg AS YieldPct,
RejectQtyKg * 100.0 / ActualQtyKg AS RejectRatePct
FROM 
	ProductionBatches pB
JOIN 
	Products P ON P.ProductID = PB.ProductID
JOIN 
	ProductionLines PL ON PL.LineID =pb.LineID
ORDER BY 
	YieldPct DESC;
	--------------------------------------------------------------------------------------------------------------
--	7. Cold Dispatch Review 
--Return Delivered dispatches sent to Cairo, Giza, or Alexandria during July and August 2026. Join through 
--ProductionBatches to Products. Display DispatchNumber, DispatchDateTime, ProductName, DestinationGovernorate, 
--QuantityCases, TruckCode, DispatchTemperatureC.
SELECT
	DispatchNumber, DispatchDateTime, ProductName, DestinationGovernorate, 
QuantityCases, TruckCode, DispatchTemperatureC
FROM
	ProductionBatches PB
JOIN 
	Products P ON P.ProductID = PB.ProductID
JOIN 
	Dispatches D ON D.BatchID = PB.BatchID
WHERE 
	D.DeliveryStatus = 'Delivered'
AND
	D.DestinationGovernorate IN ('Cairo','Giza','Alexandria')
AND 
	D.DispatchDateTime >= '2026-07-01'
AND
	D.DispatchDateTime < '2026-09-01'
ORDER BY 
	D.DispatchDateTime;
	--------------------------------------------------------------------------------------------------------------
--	8. Supplier Procurement Summary 
--For purchase orders dated in 2026, calculate for each supplier: NumberOfPOs, TotalProcurementValue from purchase 
--lines, and AverageFreightCost per purchase order. Return suppliers with at least 10 purchase orders and sort by 
--TotalProcurementValue descending.
SELECT 
	S.SupplierID,S.SupplierName,
	COUNT (*) AS NumberOfPOs,
	SUM (H.POVALUE) AS TotalProcurementValue,
	cast (AVG (H.FreightCost) AS decimal(10,2)) AS AverageFreightCost
FROM (
	SELECT 
	PO.POID,PO.SupplierID,PO.FreightCost,
	SUM (POL.OrderedQty * POL.UnitCost) AS POVALUE
	FROM 
	PurchaseOrders PO
	JOIN PurchaseOrderLines POL ON POL.POID = PO.POID 
	WHERE 
	PODate >= '2026-01-01' AND PODate < '2027-01-01'
	GROUP BY PO.POID,PO.SupplierID,PO.FreightCost) H
JOIN
	Suppliers S ON S.SupplierID = H.SupplierID
GROUP BY 
	S.SupplierID, S.SupplierName
HAVING 
	COUNT(*) >= 10
ORDER BY 
	TotalProcurementValue DESC;
	--------------------------------------------------------------------------------------------------------------
--	9. Material Fill Rate 
--For each material, calculate TotalOrderedQty, TotalReceivedQty, and FillRatePct = TotalReceivedQty * 100.0 / 
--TotalOrderedQty using all non-cancelled purchase lines. Return only materials with at least 20 purchase lines and 
--FillRatePct < 95. 
SELECT 
	M.MaterialID , M.MaterialName,
	SUM (OrderedQty) AS TotalOrderedQty,
	SUM (ReceivedQty) AS TotalReceivedQty,
	SUM (ReceivedQty) * 100.0 / SUM (OrderedQty) AS FillRatePct
FROM 
	PurchaseOrderLines POL
JOIN 
	Materials M ON M.MaterialID = POL.MaterialID 
WHERE 
	LineStatus <> 'cancelled' 
GROUP BY 
	M.MaterialID , M.MaterialName
HAVING 
	 COUNT(*) >= 20
AND SUM (ReceivedQty) * 100.0 / SUM (OrderedQty) < 95
ORDER BY 
	FillRatePct;
	--------------------------------------------------------------------------------------------------------------
--	10. Product Family Production 
--For Q2 2026, summarize production by ProductFamily. Calculate TotalBatches, TotalPlannedKg, TotalActualKg, 
--TotalRejectKg, and YieldPct = TotalActualKg * 100.0 / TotalPlannedKg. Sort by TotalActualKg descending. 
SELECT 
	P.ProductFamily,
	COUNT (*) AS TotalBatches,
	SUM (B.PlannedQtyKg) AS TotalPlannedKg,
	SUM (B.ActualQtyKg) AS TotalActualKg,
	SUM (B.RejectQtyKg) AS TotalRejectKg,
	SUM (B.ActualQtyKg) *100.0 / SUM (b.PlannedQtyKg) AS TotalRejectKg
FROM 
	ProductionBatches B
JOIN 
	Products P ON P.ProductID = B.ProductID
WHERE 
	B.ProductionDate >= '2026-04-01' AND B.ProductionDate <'2026-07-01'
GROUP BY 
	P.ProductFamily
ORDER BY 
	TotalActualKg DESC;
		--------------------------------------------------------------------------------------------------------------
--11. Raw Milk Supplier Quality 
--For IncomingMilk inspections, summarize each Dairy Farm supplier with TotalInspections, FailedInspections, 
--HoldInspections, FailRatePct, AverageTemperatureC, and AverageBacteriaCountCFU. Return suppliers with at least 
--100 inspections and show the highest FailRatePct first. 
SELECT 
	COUNT (*) AS TotalInspections,
	SUM (CASE WHEN QI.Result ='FAIL'THEN 1 ELSE 0 END) AS FailedInspections,
	SUM (CASE WHEN QI.Result ='HOLD'THEN 1 ELSE 0 END) AS HoldInspections,
	SUM (CASE WHEN QI.Result ='FAIL'THEN 1 ELSE 0 END) *100.0 / COUNT (*) AS FailRatePct,
	AVG (QI.TemperatureC) AS AverageTemperatureC,
	AVG (QI.BacteriaCountCFU) AS AverageBacteriaCountCFU
FROM
	QualityInspections QI 
JOIN 
	Suppliers S ON S.SupplierID = QI.SupplierID 
WHERE 
	QI.InspectionType = 'IncomingMilk'
AND 
	S.SupplierType = 'Dairy Farm' 
GROUP BY 
	S.SupplierID,S.SupplierName
HAVING 
	COUNT (*) >= 100
ORDER BY 
	FailRatePct DESC; 
	--------------------------------------------------------------------------------------------------------------
	--12. Products Above the Overall Reject Benchmark 
--Create an intermediate product-level summary that calculates AverageRejectRatePct for each product. Return only 
--products whose AverageRejectRatePct is greater than the overall average of the product-level reject rates. Do not use 
--a CTE for this question.
SELECT 
	PR.AverageRejectRatePct , PR.ProductName
FROM(
SELECT 
	P.ProductID , P.ProductName,
	CAST ( AVG (PB.RejectQtyKg * 100.0 / NULLIF (PB.ActualQtyKg,0)) AS decimal (10,2) ) AS AverageRejectRatePct
FROM 
	ProductionBatches PB
JOIN 
	Products P ON P.ProductID = PB.ProductID 
GROUP BY 
	P.ProductID , P.ProductName
	) PR
WHERE PR.AverageRejectRatePct > (
SELECT 
AVG (AverageRejectRatePct) 
FROM (
	SELECT 
	CAST ( AVG (R.RejectQtyKg * 100.0 / NULLIF (R.ActualQtyKg,0)) AS decimal (10,2) ) AS AverageRejectRatePct
FROM 
	ProductionBatches R 
GROUP BY R.ProductID ) H	 
	) 
ORDER BY PR.AverageRejectRatePct DESC ;
--------------------------------------------------------------------------------------------------------------
--13. Materials Above Average Purchase Value 
--For purchase orders dated in 2026, calculate TotalPurchaseValue for every material. Use a subquery to return only 
--materials whose TotalPurchaseValue is greater than the average TotalPurchaseValue across materials. Do not use a 
--CTE.
SELECT m.MaterialID, m.MaterialName,
       SUM(pol.OrderedQty * pol.UnitCost) AS TotalPurchaseValue
FROM PurchaseOrderLines pol
JOIN PurchaseOrders po ON po.POID = pol.POID
JOIN Materials m       ON m.MaterialID = pol.MaterialID
WHERE po.PODate >= '2026-01-01' AND po.PODate < '2027-01-01'
GROUP BY m.MaterialID, m.MaterialName
HAVING SUM(pol.OrderedQty * pol.UnitCost) > (
    SELECT AVG(t.Val)
    FROM (
        SELECT SUM(pol2.OrderedQty * pol2.UnitCost) AS Val
        FROM PurchaseOrderLines pol2
        JOIN PurchaseOrders po2 ON po2.POID = pol2.POID
        WHERE po2.PODate >= '2026-01-01' AND po2.PODate < '2027-01-01'
        GROUP BY pol2.MaterialID
    ) t
)
ORDER BY TotalPurchaseValue DESC;
--------------------------------------------------------------------------------------------------------------
--/14. High-Output Months 
--Use a CTE to create a monthly 2026 production summary containing MonthStart, BatchCount, TotalPlannedKg, 
--TotalActualKg, and TotalRejectKg. Return only months where TotalActualKg is greater than the average monthly 
--TotalActualKg.
WITH MonthlyProduction AS
(
    SELECT DATETRUNC( MONTH,ProductionDate) AS MonthStart,
           COUNT(*)          AS BatchCount,
           SUM(PlannedQtyKg) AS TotalPlannedKg,
           SUM(ActualQtyKg)  AS TotalActualKg,
           SUM(RejectQtyKg)  AS TotalRejectKg
    FROM ProductionBatches
    WHERE ProductionDate >= '2026-01-01' AND ProductionDate < '2027-01-01'
    GROUP BY  DATETRUNC( MONTH,ProductionDate)
)
SELECT MonthStart, BatchCount, TotalPlannedKg, TotalActualKg, TotalRejectKg
FROM MonthlyProduction
WHERE TotalActualKg > (SELECT AVG(TotalActualKg * 1.0) FROM MonthlyProduction)
ORDER BY MonthStart;
--------------------------------------------------------------------------------------------------------------
--15. Dairy Supplier Performance 
--Use at least two CTEs. One CTE should summarize 2026 raw-milk procurement value by Dairy Farm supplier. Another 
--should summarize IncomingMilk quality results by supplier. Return suppliers whose procurement value is above the 
--average dairy-supplier procurement value and whose PassRatePct is at least 90%.
WITH RawMilkProcurement AS (
    SELECT s.SupplierID, s.SupplierName,
           SUM(pol.OrderedQty * pol.UnitCost) AS ProcurementValue
    FROM PurchaseOrders po
    JOIN PurchaseOrderLines pol ON pol.POID = po.POID
    JOIN Materials m            ON m.MaterialID = pol.MaterialID
    JOIN Suppliers s            ON s.SupplierID = po.SupplierID
    WHERE po.PODate >= '2026-01-01' AND po.PODate < '2027-01-01'
      AND s.SupplierType = 'Dairy Farm'
      AND m.MaterialCategory = 'Raw Milk'
    GROUP BY s.SupplierID, s.SupplierName
),
MilkQuality AS (
    SELECT SupplierID,
           COUNT(*) AS TotalInspections,
           SUM(CASE WHEN Result = 'Pass' THEN 1 ELSE 0 END) AS PassedInspections,
           CAST(SUM(CASE WHEN Result = 'Pass' THEN 1 ELSE 0 END) * 100.0
     / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS PassRatePct
    FROM QualityInspections
    WHERE InspectionType = 'IncomingMilk'
    GROUP BY SupplierID
)
SELECT rp.SupplierID, rp.SupplierName, rp.ProcurementValue,
       mq.TotalInspections, mq.PassRatePct
FROM RawMilkProcurement rp
JOIN MilkQuality mq ON mq.SupplierID = rp.SupplierID
WHERE rp.ProcurementValue > (SELECT AVG(ProcurementValue) FROM RawMilkProcurement)
  AND mq.PassRatePct >= 90
ORDER BY rp.ProcurementValue DESC;
--------------------------------------------------------------------------------------------------------------
--16. Top Suppliers Inside Each Supplier Type 
--Create a 2026 supplier procurement summary, then use DENSE_RANK to rank suppliers by TotalProcurementValue 
--inside each SupplierType. Return only the top 3 ranks from each type. 
WITH suppliersummary AS (
	SELECT
		S.SupplierID,S.SupplierName,S.SupplierType,
		SUM (POL.OrderedQty * POL.UnitCost) AS TotalProcurementValue
	FROM PurchaseOrders PO
	JOIN PurchaseOrderLines POL ON POL.POID = PO.POID
	JOIN Suppliers S ON S.SupplierID = PO.SupplierID
	WHERE PO.PODate >= '2026-01-01' AND PO.PODate < '2027-01-01'
	GROUP BY S.SupplierID,S.SupplierName,S.SupplierType
),
RANKED AS (
	SELECT * , DENSE_RANK() OVER (PARTITION BY SupplierType
									ORDER BY TotalProcurementValue DESC ) AS VALUERANK
	FROM suppliersummary
	)
	SELECT SupplierType,VALUERANK,SupplierID,SupplierName,TotalProcurementValue
	FROM RANKED
	WHERE VALUERANK <= 3
	ORDER BY SupplierType,VALUERANK;
	--------------------------------------------------------------------------------------------------------------
	--17. Latest Three Purchase Orders per Supplier 
--Use ROW_NUMBER to number purchase orders from newest to oldest inside each SupplierID. Return only the latest 3 
--purchase orders for every supplier, including SupplierName, PONumber, PODate, POStatus, and FreightCost.
WITH NUMPEREDPO AS (
	SELECT PO.SupplierID,S.SupplierName, PO.PONumber,PO.PODate,PO.POStatus,PO.FreightCost,
	ROW_NUMBER() OVER (PARTITION BY PO.SupplierID
						ORDER BY PO.PODATE DESC,PO.POID DESC) AS RN

	FROM PurchaseOrders PO
	JOIN Suppliers S ON S.SupplierID = PO.SupplierID 
	)
SELECT SupplierID, SupplierName, PONUMBER, PODate, POStatus, FreightCost, RN AS PORECENCYNO
FROM NUMPEREDPO
WHERE RN <= 3
ORDER BY SupplierID, RN;
	--------------------------------------------------------------------------------------------------------------
	--18. Best Batches per Product 
--For 2026 batches, calculate YieldPct for every batch. Use RANK or DENSE_RANK to rank batches by YieldPct inside 
--each ProductID. Return the top 5 ranked batches for every product.
WITH BATCHYIELD AS (
	SELECT 
		B.ProductID,P.ProductName,B.BatchCode,B.ProductionDate,
		CAST(CAST(B.ActualQtyKg * 100.0 / NULLIF(B.PlannedQtyKg, 0) AS DECIMAL(10,2)) AS VARCHAR(10)) + '%' AS YieldPct
	FROM ProductionBatches B
	JOIN Products P ON P.ProductID = B.ProductID
	WHERE B.ProductionDate >= '2026-01-01' AND B.ProductionDate < '2027-01-01'
),
RANKED AS ( SELECT *, DENSE_RANK() OVER (PARTITION BY ProductID ORDER BY YieldPct DESC ) AS YIELDRANK
FROM BATCHYIELD
)
SELECT ProductID,ProductName,BatchCode,ProductionDate,YieldPct,YIELDRANK
FROM RANKED
WHERE YIELDRANK <= 5
ORDER BY ProductID,YIELDRANK,BatchCode;
--------------------------------------------------------------------------------------------------------------
--19. Running Production Output 
--For every product, show each 2026 batch in production-date order and calculate RunningActualKg using SUM as a 
--window function partitioned by ProductID. Include ProductName, BatchCode, ProductionDate, ActualQtyKg, and 
--RunningActualKg.
SELECT 
    P.ProductID, 
    P.ProductName,
    B.BatchCode,
    B.ProductionDate,
    B.ActualQtyKg,
    SUM(B.ActualQtyKg) OVER (
        PARTITION BY B.ProductID
        ORDER BY B.ProductionDate, B.BatchID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningActualKg
FROM ProductionBatches B
JOIN Products P ON P.ProductID = B.ProductID 
WHERE B.ProductionDate >= '2026-01-01' 
  AND B.ProductionDate <  '2027-01-01'
ORDER BY P.ProductID, B.ProductionDate, B.BatchID;
--------------------------------------------------------------------------------------------------------------
--20. Material Usage Variance Benchmark 
--Use a CTE to calculate each batch total MaterialVarianceCost = SUM((ActualQty - PlannedQty) * UnitCost). Then add 
--the product average MaterialVarianceCost using AVG as a window function partitioned by ProductID. Return batches 
--above their product average and rank them from highest variance cost to lowest within each product.
WITH BATCHVariance AS (
	SELECT 
		B.ProductID ,B.BatchID , B.BatchCode,
	SUM (( M.ActualQty - M.PlannedQty ) * M.UnitCost) AS MaterialVarianceCost
	FROM  BatchMaterialUsage M
	JOIN ProductionBatches B ON B.BatchID = M.BatchID
	GROUP BY B.ProductID ,B.BatchID , B.BatchCode 
	),
WithAvg AS (
SELECT 
	*, 
	AVG(MaterialVarianceCost) OVER (PARTITION BY ProductID )
	AS PRODUCTAVGVarianceCost
FROM BATCHVariance
	),
RANKED AS (
SELECT 
	*,
	DENSE_RANK () OVER (PARTITION BY ProductID
		ORDER BY MaterialVarianceCost DESC ) AS varianceRANK
FROM WithAvg
WHERE MaterialVarianceCost > PRODUCTAVGVarianceCost
)
SELECT 
	 R.ProductID , P.ProductName, R.BatchCode,
	 R.BatchID,R.MaterialVarianceCost,
	R.PRODUCTAVGVarianceCost,R.varianceRANK
FROM RANKED R
JOIN Products P ON P.ProductID = R.ProductID
ORDER BY R.ProductID, R.varianceRANK;
--------------------------------------------------------------------------------------------------------------
--21. Cumulative Quality Failures 
--Create a monthly quality summary by InspectionType with TotalChecks and FailedChecks. Then calculate 
--CumulativeFailures using SUM as a window function partitioned by InspectionType and ordered by MonthStart. 
--Return all months from 2026. 
WITH monthlyquality AS(
	SELECT 
		InspectionType,
		CAST (DATETRUNC (MONTH, InspectionDateTime) AS DATE ) AS MONTHSTART,
		COUNT (*) AS TotalChecks,
		SUM ( CASE when Result = 'FAIL' THEN 1 ELSE 0 END ) AS FailedChecks
	FROM QualityInspections 
	WHERE InspectionDateTime >= '2026-01-01' AND InspectionDateTime < '2027-01-01'
	GROUP BY 
		InspectionType,
		CAST (DATETRUNC (MONTH, InspectionDateTime) AS DATE )
)
SELECT InspectionType, MONTHSTART, TotalChecks, FailedChecks, 
	SUM (FailedChecks) OVER ( PARTITION BY InspectionType
							ORDER BY MONTHSTART
							ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS CumulativeFailures

FROM monthlyquality
ORDER BY InspectionType,MONTHSTART;
--------------------------------------------------------------------------------------------------------------
--22. Monthly Production Line Ranking 
--Use a CTE to summarize each ProductionLine by month in 2026 with BatchCount, TotalActualKg, TotalRejectKg, and 
--AverageYieldPct. Rank lines inside each month by TotalActualKg using DENSE_RANK and return only the top 2 ranks 
--per month.
WITH LineMonth AS (
    SELECT l.LineID, l.LineCode,
           Datetrunc( MONTH, b.ProductionDate) AS MonthStart,
           COUNT(*)           AS BatchCount,
           SUM(b.ActualQtyKg) AS TotalActualKg,
           SUM(b.RejectQtyKg) AS TotalRejectKg,
           cast( AVG(b.ActualQtyKg * 100.0 / b.PlannedQtyKg)AS decimal(10,2)) AS AverageYieldPct
    FROM dbo.ProductionBatches b
    JOIN dbo.ProductionLines l ON l.LineID = b.LineID
    WHERE b.ProductionDate >= '2026-01-01' AND b.ProductionDate < '2027-01-01'
    GROUP BY l.LineID, l.LineCode,
            Datetrunc( MONTH, b.ProductionDate)
),
Ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY MonthStart ORDER BY TotalActualKg DESC) AS LineRank
    FROM LineMonth
)
SELECT MonthStart, LineRank, LineCode, BatchCount, TotalActualKg, TotalRejectKg, AverageYieldPct
FROM Ranked
WHERE LineRank <= 2
ORDER BY MonthStart, LineRank;
---------------------------------------------------------------------------------------------------------------
--23. Distributor Product Mix 
--Join Dispatches -> ProductionBatches -> Products. For each DistributorName and ProductFamily, calculate TotalCases. 
--Use a window SUM to calculate the distributor total cases and derive ContributionPct. Then rank ProductFamily 
--inside each distributor by TotalCases and return the top 2 ranks.
WITH DISTFAMILY AS (
		SELECT D.DistributorName , P.ProductFamily,
			SUM (D.QuantityCases) AS TOTALCASES
		FROM Dispatches D
		JOIN ProductionBatches B ON B.BatchID = D.BatchID
		JOIN Products P ON P.ProductID = B.ProductID 
		GROUP BY D.DistributorName , P.ProductFamily
),
WITHTOTALS AS (
	SELECT *,
	SUM (TOTALCASES) OVER (PARTITION BY DistributorName) AS distributortotalcases
	FROM DISTFAMILY
),
RANKED AS ( 
	SELECT *,
		cast ( (TOTALCASES * 100.0 / distributortotalcases ) AS decimal (10,2) )  AS ContributionPct,
		DENSE_RANK() OVER (PARTITION BY DistributorName ORDER BY TOTALCASES DESC ) AS FamilyRank
	FROM WITHTOTALS
)
SELECT  DistributorName, ProductFamily, TotalCases, DistributorTotalCases, ContributionPct, FamilyRank
FROM RANKED
WHERE FamilyRank <= 2
ORDER BY DistributorName, FamilyRank;
--------------------------------------------------------------------------------------------------------------
--24. Purchased vs Consumed Material Balance 
--Use one CTE to summarize 2026 ReceivedQty from PurchaseOrderLines by MaterialID, and a second CTE to 
--summarize 2026 ActualQty from BatchMaterialUsage by MaterialID using ProductionBatches for the date. Join the 
--summaries, calculate NetBalanceQty = ReceivedQty - UsedQty and UsageToReceiptPct. Return materials where 
--UsedQty > ReceivedQty and rank the shortages from most severe to least severe using a ranking window. 
WITH Received AS (
		SELECT L.MaterialID, SUM (L.ReceivedQty) AS ReceivedQty
		FROM PurchaseOrderLines L
		JOIN PurchaseOrders O ON O.POID = L.POID 
		WHERE O.PODate >= '2026-01-01' AND O.PODate < '2027-01-01'
		GROUP BY L.MaterialID
),
Used AS (
    SELECT u.MaterialID, SUM(u.ActualQty) AS UsedQty
    FROM BatchMaterialUsage u
    JOIN ProductionBatches b ON b.BatchID = u.BatchID
    WHERE b.ProductionDate >= '2026-01-01' AND b.ProductionDate < '2027-01-01'
    GROUP BY u.MaterialID
),
Balance AS (
    SELECT m.MaterialID, m.MaterialName,
           ISNULL(r.ReceivedQty, 0) AS ReceivedQty,
           u.UsedQty,
           ISNULL(r.ReceivedQty, 0) - u.UsedQty AS NetBalanceQty,
           u.UsedQty * 100.0 / NULLIF(r.ReceivedQty, 0) AS UsageToReceiptPct
    FROM Used u
    JOIN Materials m ON m.MaterialID = u.MaterialID
    LEFT JOIN Received r ON r.MaterialID = u.MaterialID
)
SELECT RANK() OVER (ORDER BY NetBalanceQty ASC) AS ShortageRank,
       MaterialID, MaterialName, ReceivedQty, UsedQty, NetBalanceQty, UsageToReceiptPct
FROM Balance
WHERE UsedQty > ReceivedQty
ORDER BY ShortageRank;
	