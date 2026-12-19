--- KPIS ---
SELECT
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    avg(Quantity) AS Avg_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue,
    Round(AVG(TotalAmount),2) AS Average_Order_Value
FROM Orders;

-- اجمالي الاوردارات التي تم ايصالها 
SELECT COUNT(DISTINCT OrderID) AS Total_Orders_Delivered
FROM Orders 
WHERE OrderStatus = 'Delivered';

-- اجمالي الايرادات التي تم ايصالها
SELECT  Round(SUM(TotalAmount),2) AS Total_Revenue
FROM Orders
WHERE OrderStatus = 'Delivered';
--------------------------------------------------------

-- تحليل الإيرادات وعدد الطلبات حسب السنة
SELECT
    YEAR(OrderDate) AS Sales_Year,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM Orders
GROUP BY YEAR(OrderDate)
ORDER BY Sales_Year;

-- تحليل المبيعات حسب السنة والشهر
SELECT
    YEAR(OrderDate) AS Sales_Year,
    MONTH(OrderDate) AS Sales_Month,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(TotalAmount) AS Total_Revenue
FROM Orders
GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate)
ORDER BY
    Sales_Year,
    Sales_Month;

-- تحديد أعلى شهر في كل سنة من حيث الإيرادات
WITH MonthlySales AS
(
    SELECT
        YEAR(OrderDate) AS Sales_Year,
        MONTH(OrderDate) AS Sales_Month,
        COUNT(DISTINCT OrderID) AS Total_Orders,
        SUM(Quantity) AS Total_Units_Sold,
        SUM(TotalAmount) AS Total_Revenue,
        ROW_NUMBER() OVER
        (
            PARTITION BY YEAR(OrderDate)
            ORDER BY SUM(TotalAmount) DESC
        ) AS Month_Rank
    FROM dbo.Orders
    GROUP BY
        YEAR(OrderDate),
        MONTH(OrderDate)
)

SELECT
    Sales_Year,
    Sales_Month,
    Total_Orders,
    Total_Units_Sold,
    Total_Revenue
FROM MonthlySales
WHERE Month_Rank = 1
ORDER BY
    Sales_Year ;
    
---------------------------------------------------------------------------------
-- تحليل المبيعات حسب Category
SELECT
    p.Category,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM Orders O
left join Products P
on o.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY Total_Revenue DESC;

-- تحليل المبيعات حسب Category ,YEAR 
SELECT
    Category,YEAR(OrderDate) AS Sales_Year,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM Orders O
left join Products P
on o.ProductID = p.ProductID
GROUP BY Category,YEAR(OrderDate) 
ORDER BY Sales_Year,Total_Revenue DESC;

-- تحديد أعلى منتج من حيث الإيرادات داخل كل Category
WITH ProductRevenue AS
(
    SELECT
        P.Category,
        P.ProductName,
        SUM(O.TotalAmount) AS Total_Revenue,
        ROW_NUMBER() OVER
        (
            PARTITION BY P.Category
            ORDER BY SUM(O.TotalAmount) DESC
        ) AS Product_Rank
    FROM dbo.Orders AS O
    INNER JOIN dbo.Products AS P
        ON O.ProductID = P.ProductID
    GROUP BY
        P.Category,
        P.ProductName
)

SELECT
    Category,
    ProductName,
    Total_Revenue
FROM ProductRevenue
WHERE Product_Rank = 1
ORDER BY
    Category;

-----------------------------------------------
-- تحديد أكثر المنتجات مبيعًا من حيث الطلبات
SELECT TOP 10
    P.ProductID,
    P.ProductName,
    SUM(O.Quantity) AS Total_Units_Sold
FROM dbo.Orders AS O
INNER JOIN dbo.Products AS P
    ON O.ProductID = P.ProductID
GROUP BY
    P.ProductID,
    P.ProductName
ORDER BY
    Total_Units_Sold DESC;

    
 -- تحديد أكثر المنتجات مبيعًا من حيث الايرادات
SELECT TOP 10
    P.ProductID,
    P.ProductName,
    SUM(O.TotalAmount) AS Total_Revenue
FROM dbo.Orders AS O
INNER JOIN dbo.Products AS P
    ON O.ProductID = P.ProductID
GROUP BY
    P.ProductID,
    P.ProductName
ORDER BY
   Total_Revenue DESC;

    -- ترتيب المنتجات حسب إجمالي الإيرادات  
SELECT
    P.ProductID,
    P.ProductName,
    SUM(O.TotalAmount) AS Total_Revenue,
    RANK() OVER
    (
        ORDER BY SUM(O.TotalAmount) DESC
    ) AS Revenue_Rank
FROM dbo.Orders AS O
INNER JOIN dbo.Products AS P
    ON O.ProductID = P.ProductID
GROUP BY
    P.ProductID,
    P.ProductName
ORDER BY
    Revenue_Rank;

-- استخراج أعلى 10 Brands من حيث إجمالي الإيرادات
SELECT TOP 10
    p.Brand,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM Orders O
inner join Products P
on o.ProductID = p.ProductID
GROUP BY p.Brand
ORDER BY Total_Revenue DESC;

-- تحديد أكثر العملاء من حيث عدد الطلبات
SELECT TOP 10
    C.CustomerID,
    C.CustomerName,
    COUNT(DISTINCT O.OrderID) AS Total_Orders,
    SUM(O.TotalAmount) AS Total_Revenue
FROM dbo.Orders AS O
INNER JOIN dbo.Customers AS C
    ON O.CustomerID = C.CustomerID
GROUP BY
    C.CustomerID,
    C.CustomerName
ORDER BY
    Total_Orders DESC;

    --  تحديد أكثر العملاء من حيث عدد الطلبات ودولتهم ومدينتهم

    SELECT TOP 10
    C.CustomerID,
    C.CustomerName,
    Country,City,
    COUNT(DISTINCT O.OrderID) AS Total_Orders,
    SUM(O.TotalAmount) AS Total_Revenue
FROM dbo.Orders AS O
INNER JOIN dbo.Customers AS C
    ON O.CustomerID = C.CustomerID
GROUP BY
    C.CustomerID,
    C.CustomerName,
    Country,City
ORDER BY
    Total_Orders DESC;

-- تحديد أكثر العملاء تحقيقًا للإيرادات
WITH CustomerSales AS
(
    SELECT
        CustomerID,
        SUM(TotalAmount) AS Total_Revenue,
        COUNT(DISTINCT OrderID) AS Total_Orders
    FROM dbo.Orders
    GROUP BY
        CustomerID
)

SELECT TOP 10
    C.CustomerID,
    C.CustomerName,
    CS.Total_Orders,
    CS.Total_Revenue
FROM CustomerSales AS CS
INNER JOIN dbo.Customers AS C
    ON CS.CustomerID = C.CustomerID
ORDER BY
    CS.Total_Revenue DESC;

    -- تحديد العملاء الذين يتجاوز إنفاقهم متوسط إنفاق جميع العملاء
SELECT
    C.CustomerID,
    C.CustomerName,
    SUM(O.TotalAmount) AS Total_Revenue
FROM dbo.Orders AS O
INNER JOIN dbo.Customers AS C
    ON O.CustomerID = C.CustomerID
GROUP BY
    C.CustomerID,
    C.CustomerName
HAVING
    SUM(O.TotalAmount) >
    (
        SELECT
            AVG(Customer_Revenue)
        FROM
        (
            SELECT
                CustomerID,
                SUM(TotalAmount) AS Customer_Revenue
            FROM dbo.Orders
            GROUP BY
                CustomerID
        ) AS CustomerSales
    )
ORDER BY
    Total_Revenue DESC;

--------------------------------------------------------------
-- تحديد أعلى الدول من حيث إجمالي المبيعات
SELECT TOP 2
    Country,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(TotalAmount) AS Total_Revenue
FROM Orders
GROUP BY
    Country
ORDER BY
    Total_Revenue DESC;

    -- تحديد أعلى المدن , من حيث إجمالي المبيعات
SELECT TOP 10
    City,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM dbo.Orders
GROUP BY
    City
ORDER BY
    Total_Revenue DESC;

    -- تحديد أعلى الولايات من حيث إجمالي المبيعات
SELECT TOP 10
    State,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM dbo.Orders
GROUP BY
    State
ORDER BY
    Total_Revenue DESC;

    -- تحديد أعلى البائعين من حيث إجمالي المبيعات
SELECT TOP 10
    SellerID,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM dbo.Orders
GROUP BY
    SellerID
ORDER BY
    Total_Revenue DESC;

--------------------------------------------
-- تحليل الطلبات حسب حالة الطلب
SELECT
    OrderStatus,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM dbo.Orders
GROUP BY
    OrderStatus
ORDER BY
    Total_Orders DESC;

-- حساب نسبة الطلبات التي تم توصيلها 
SELECT
    COUNT(DISTINCT CASE
        WHEN OrderStatus = 'Delivered' THEN OrderID
    END) * 100.0
    / COUNT(DISTINCT OrderID) AS Delivered_Rate
FROM Orders;

-- حساب نسبة الطلبات التي تم شحنها 
SELECT
    COUNT(DISTINCT CASE
        WHEN OrderStatus = 'Shipped' THEN OrderID
    END) * 100.0
    / COUNT(DISTINCT OrderID) AS Shipped_Rate
FROM Orders;


-- حساب نسبة الطلبات التي تحت الانتظار 
SELECT
    COUNT(DISTINCT CASE
        WHEN OrderStatus = 'Pending' THEN OrderID
    END) * 100.0
    / COUNT(DISTINCT OrderID) AS Pending_Rate
FROM Orders;


-- حساب نسبة الطلبات المرتجعة
SELECT
    COUNT(DISTINCT CASE
        WHEN OrderStatus = 'Returned' THEN OrderID
    END) * 100.0
    / COUNT(DISTINCT OrderID) AS Return_Rate
FROM Orders;

-- حساب نسبة الطلبات الملغاة
SELECT
    COUNT(DISTINCT CASE
        WHEN OrderStatus = 'Cancelled' THEN OrderID
    END) * 100.0
    / COUNT(DISTINCT OrderID) AS Cancelled_Rate
FROM Orders;

-- تحليل طرق الدفع
SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    Round(SUM(TotalAmount),2) AS Total_Revenue
FROM dbo.Orders
GROUP BY
    PaymentMethod
ORDER BY
    Total_Orders DESC;
    --------------------------------------------------------------------------------
