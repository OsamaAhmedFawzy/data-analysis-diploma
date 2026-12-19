
-- 1. توحيد صيغ النصوص وإزالة المسافات الزائدة
UPDATE Amazon_Data
SET 
    Category = UPPER(TRIM(Category)),
    PaymentMethod = UPPER(TRIM(PaymentMethod)),
    CustomerName = TRIM(CustomerName),
    City = TRIM(City);


-- 2. تصحيح القيم السالبة غير المنطقية
UPDATE Amazon_Data
SET Quantity = ABS(Quantity)
WHERE Quantity < 0;

 
-- 3. معالجة التواريخ غير الصالحة وتوحيد صيغة التاريخ
UPDATE Amazon_Data
SET OrderDate = CASE 
    WHEN ISDATE(OrderDate) = 1 THEN CAST(OrderDate AS DATE)
    ELSE '2020-01-01'
END;


-- 4. التعامل مع القيم المفقودة (NULL Values)
UPDATE Amazon_Data
SET 
    CustomerName = ISNULL(CustomerName, 'Unknown'),
    Category = ISNULL(Category, 'UNKNOWN'),
    PaymentMethod = ISNULL(PaymentMethod, 'UNKNOWN'),
    OrderStatus = ISNULL(OrderStatus, 'UNKNOWN'),
    City = ISNULL(City, 'Unknown');

-- استبدال الأسعار المفقودة بالمتوسط العام لأسعار المنتجات
WITH AveragePrice AS (
    SELECT AVG(UnitPrice) AS AvgPrice FROM Amazon_Data WHERE UnitPrice IS NOT NULL
)
UPDATE Amazon_Data
SET UnitPrice = (SELECT AvgPrice FROM AveragePrice)
WHERE UnitPrice IS NULL;


-- 5. حذف الصفوف المكررة بالكامل (Duplicate Elimination)
WITH CTE_Duplicates AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY OrderID, CustomerID, ProductID, OrderDate, Quantity, UnitPrice 
               ORDER BY OrderID
           ) AS RowNum
    FROM Amazon_Data
)
DELETE FROM CTE_Duplicates
WHERE RowNum > 1;


-- 6. التعامل مع القيم الشاذة (Outliers)
UPDATE Amazon_Data
SET UnitPrice = UnitPrice / 100
WHERE UnitPrice > 5000;


-- 7. تقريب الأسعار المادية مثل UnitPrice و TotalAmount و ShippingCost إلى رقمين عشريين
UPDATE Amazon_Data
SET 
    UnitPrice    = ROUND(UnitPrice, 2),
    Tax          = ROUND(Tax, 2),
    ShippingCost = ROUND(ShippingCost, 2),
    TotalAmount  = ROUND(TotalAmount, 2),
    Discount     = ROUND(Discount, 3);

