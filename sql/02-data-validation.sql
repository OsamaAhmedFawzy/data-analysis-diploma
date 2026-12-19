-- معرفة عدد الصفوف بعد عملية التنظيف
SELECT 
    COUNT(*) AS Total_Rows
FROM Amazon_Data;

-- التأكد من عدم وجود OrderID مكرر
SELECT 
    OrderID,
    COUNT(*) AS Occurrences
FROM Amazon_Data
GROUP BY OrderID
HAVING COUNT(*) > 1;

-- البحث عن قيم Quantity غير المنطقية
SELECT 
    COUNT(*) AS Invalid_Quantity_Rows
FROM Amazon_Data
WHERE Quantity <= 0;

-- البحث عن أسعار غير منطقية
SELECT 
    COUNT(*) AS Invalid_UnitPrice_Rows
FROM Amazon_Data
WHERE UnitPrice <= 0;

-- التأكد من أن الخصم داخل النطاق الصحيح
SELECT 
    COUNT(*) AS Invalid_Discount_Rows
FROM Amazon_Data
WHERE Discount < 0 
   OR Discount > 1;

-- فحص NULL في الأعمدة المهمة للتحليل
SELECT
    SUM(CASE WHEN OrderID IS NULL THEN 1 ELSE 0 END) AS Null_OrderID,
    SUM(CASE WHEN OrderDate IS NULL THEN 1 ELSE 0 END) AS Null_OrderDate,
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) AS Null_CustomerID,
    SUM(CASE WHEN ProductID IS NULL THEN 1 ELSE 0 END) AS Null_ProductID,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Null_Quantity,
    SUM(CASE WHEN UnitPrice IS NULL THEN 1 ELSE 0 END) AS Null_UnitPrice,
    SUM(CASE WHEN TotalAmount IS NULL THEN 1 ELSE 0 END) AS Null_TotalAmount
FROM Amazon_Data;

-- معرفة حالات الطلبات الموجودة بعد التنظيف
SELECT
    OrderStatus,
    COUNT(*) AS Orders_Count
FROM Amazon_Data
GROUP BY OrderStatus
ORDER BY Orders_Count DESC;