USE SalesDB_Group3;
GO

/* ============================================================
   SalesDB_Group3 - Solutions
   JOINs, Subqueries & CTEs

   NOTE: Table/column names are assumed. Adjust to your schema:
   Customers    (CustomerID, CustomerName, City, CustomerSegment, Status)
   Orders       (OrderID, OrderDate, CustomerID, SalesRepID, SalesChannel, TotalAmount, OrderStatus)
   SalesReps    (SalesRepID, SalesRepName, Region)
   Products     (ProductID, ProductName, Category, UnitPrice, Status)
   OrderDetails (OrderID, ProductID, Quantity, LineTotal)
   Payments     (PaymentID, PaymentDate, CustomerID, PaymentMethod, Amount, PaymentStatus)
   Returns      (ReturnID, ReturnDate, ProductID, ReturnReason, ReturnQuantity, RefundAmount, ReturnStatus)
   ============================================================ */


/* ============================================================
   PART A - JOINS
   ============================================================ */

-- Question 1 - Customer Orders
SELECT o.OrderID, o.OrderDate, c.CustomerName, c.City,
       c.CustomerSegment, o.SalesChannel, o.TotalAmount
FROM Orders o
JOIN Customers c ON c.CustomerID = o.CustomerID
WHERE c.Status = 'Active'
  AND o.OrderDate >= '2025-07-01' AND o.OrderDate < '2025-07-16'
  AND o.OrderStatus <> 'Cancelled'
ORDER BY o.OrderDate DESC, o.OrderID DESC;
----------------------------------------------------------------------
-- Question 2 - Monthly Sales Rep Performance
SELECT DATETRUNC(MONTH,(OrderDate)) AS MonthStart,
SR.SalesRepName, SR.Region,
COUNT(*) AS TotalOrders,
SUM (O.TotalAmount) AS TotalSales
FROM Orders O
JOIN SalesReps sr on sr.SalesRepID = o.SalesRepID
WHERE O.OrderDate >= '2025-01-01' AND O.OrderDate < '2026-01-01'
AND O.OrderStatus != 'cancelled'
GROUP BY DATETRUNC(MONTH,(OrderDate)),
SR.SalesRepName, SR.Region
ORDER BY MONTHSTART,TotalSales DESC;
----------------------------------------------------------------------
-- Question 3 - Product Sales Summary
SELECT p.ProductID, p.ProductName, p.Category,
       SUM(od.Quantity) AS TotalQuantitySold,
       SUM(od.LineTotal) AS TotalSales
FROM OrderDetails od
JOIN Orders o   ON o.OrderID = od.OrderID
JOIN Products p ON p.ProductID = od.ProductID
WHERE o.OrderDate >= '2025-01-01' AND o.OrderDate < '2026-01-01'
  AND o.OrderStatus <> 'Cancelled'
  AND p.Category = 'Electronics'
GROUP BY p.ProductID, p.ProductName, p.Category
ORDER BY TotalSales DESC;
----------------------------------------------------------------------
-- Question 4 - Customer Payments
SELECT pay.PaymentID, pay.PaymentDate, c.CustomerName, c.City,
       pay.PaymentMethod, pay.Amount
FROM Payments pay
JOIN Customers c ON c.CustomerID = pay.CustomerID
WHERE pay.PaymentStatus = 'Paid'
  AND pay.PaymentDate >= '2025-01-01' AND pay.PaymentDate < '2026-01-01'
ORDER BY pay.PaymentDate DESC, pay.PaymentID DESC;
----------------------------------------------------------------------
-- Question 5 - Product Returns
SELECT r.ReturnID, r.ReturnDate, p.ProductName, p.Category,
       r.ReturnReason, r.ReturnQuantity, r.RefundAmount, r.ReturnStatus
FROM Returns r
JOIN Products p ON p.ProductID = r.ProductID
WHERE r.ReturnDate >= '2025-01-01' AND r.ReturnDate < '2026-01-01'
  AND r.ReturnStatus != 'Rejected'
ORDER BY r.ReturnDate DESC, r.ReturnID DESC;
----------------------------------------------------------------------
/* ============================================================
   PART B - SUBQUERIES
   ============================================================ */

-- Question 6 - Orders Above Average
SELECT OrderID, OrderDate, CustomerID, SalesChannel, TotalAmount
FROM Orders
WHERE OrderDate >= '2025-01-01' AND OrderDate < '2026-01-01'
  AND OrderStatus != 'Cancelled'
  AND TotalAmount > (
        SELECT AVG(TotalAmount)
        FROM Orders
        WHERE OrderDate >= '2025-01-01' AND OrderDate < '2026-01-01'
          AND OrderStatus != 'Cancelled')
ORDER BY TotalAmount DESC;
----------------------------------------------------------------------
-- Question 7 - Products Above Average Price
SELECT ProductID, ProductName, Category, UnitPrice
FROM Products
WHERE Status = 'Active'
  AND UnitPrice > (SELECT AVG(UnitPrice) FROM Products WHERE Status = 'Active')
ORDER BY UnitPrice DESC;
----------------------------------------------------------------------
-- Question 8 - Customers Who Ordered in September
-- (add AND OrderStatus <> 'Cancelled' inside the subquery if required)
SELECT CustomerID, CustomerName, City, CustomerSegment, Status
FROM Customers
WHERE Status = 'Active'
  AND CustomerID IN (
        SELECT CustomerID
        FROM Orders
        WHERE OrderDate >= '2025-09-01' AND OrderDate < '2025-10-01')
ORDER BY CustomerName;
----------------------------------------------------------------------


/* ============================================================
   PART C - CTEs
   ============================================================ */

-- Question 9 - Customers Above Average Spending
WITH CustomerSpend AS (
    SELECT c.CustomerID, c.CustomerName,
           COUNT(*) AS TotalOrders,
           SUM(o.TotalAmount) AS TotalSpent
    FROM Orders o
    JOIN Customers c ON c.CustomerID = o.CustomerID
    WHERE o.OrderDate >= '2025-01-01' AND o.OrderDate < '2026-01-01'
      AND o.OrderStatus != 'Cancelled'
    GROUP BY c.CustomerID, c.CustomerName
)
SELECT CustomerID, CustomerName, TotalOrders, TotalSpent
FROM CustomerSpend
WHERE TotalSpent > (SELECT AVG(TotalSpent) FROM CustomerSpend)
ORDER BY TotalSpent DESC;
----------------------------------------------------------------------

-- Question 10 - Months Above Average Sales
WITH MonthlySales AS (
    SELECT DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart,
           COUNT(*) AS TotalOrders,
           SUM(TotalAmount) AS TotalSales
    FROM Orders
    WHERE OrderDate >= '2025-01-01' AND OrderDate < '2026-01-01'
      AND OrderStatus != 'Cancelled'
    GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)
)
SELECT MonthStart, TotalOrders, TotalSales
FROM MonthlySales
WHERE TotalSales > (SELECT AVG(TotalSales) FROM MonthlySales)
ORDER BY MonthStart;
----------------------------------------------------------------------
