
-- إنشاء View
CREATE VIEW dbo.vw_Amazon_Sales_Dashboard
AS

-- اختيار بيانات الطلب والعميل والمنتج
SELECT
    O.OrderID,
    O.OrderDate,

    O.CustomerID,
    C.CustomerName,

    O.ProductID,
    P.ProductName,
    P.Category,
    P.Brand,

    O.Quantity,
    O.UnitPrice,
    O.Discount,
    O.Tax,
    O.ShippingCost,
    O.TotalAmount,

    O.PaymentMethod,
    O.OrderStatus,

    O.City,
    O.State,
    O.Country,

    O.SellerID

FROM dbo.Orders AS O
INNER JOIN dbo.Customers AS C
    ON O.CustomerID = C.CustomerID
INNER JOIN dbo.Products AS P
    ON O.ProductID = P.ProductID;