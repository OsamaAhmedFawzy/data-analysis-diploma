-- إنشاء جدول العملاء
CREATE TABLE Customers
(
    CustomerID NVARCHAR(50) NOT NULL,
    CustomerName NVARCHAR(50) NULL,

    CONSTRAINT PK_Customers
        PRIMARY KEY (CustomerID)
);

-- إدخال CustomerID و CustomerName مرة واحدة لكل عميل
INSERT INTO Customers
(
    CustomerID,
    CustomerName
)
SELECT
    CustomerID,
    MAX(CustomerName) AS CustomerName
FROM dbo.Amazon_Data
GROUP BY CustomerID;



-- إنشاء جدول المنتجات
CREATE TABLE Products
(
    ProductID NVARCHAR(50) NOT NULL,
    ProductName NVARCHAR(50) NOT NULL,
    Category NVARCHAR(50) NULL,
    Brand NVARCHAR(50) NOT NULL,

    CONSTRAINT PK_Products
        PRIMARY KEY (ProductID)
);

-- إدخال كل منتج مرة واحدة فقط
INSERT INTO dbo.Products
(
    ProductID,
    ProductName,
    Category,
    Brand
)
SELECT
    ProductID,
    MAX(ProductName),
    MAX(Category),
    MAX(Brand)
FROM dbo.Amazon_Data
GROUP BY ProductID;



-- إنشاء جدول الاوردرات
CREATE TABLE Orders
(
    OrderID NVARCHAR(50) NOT NULL,
    OrderDate NVARCHAR(50) NOT NULL,
    CustomerID NVARCHAR(50) NOT NULL,
    ProductID NVARCHAR(50) NOT NULL,
    Quantity SMALLINT NOT NULL,
    UnitPrice FLOAT NULL,
    Discount FLOAT NOT NULL,
    Tax FLOAT NOT NULL,
    ShippingCost FLOAT NOT NULL,
    TotalAmount FLOAT NOT NULL,
    PaymentMethod NVARCHAR(50) NULL,
    OrderStatus NVARCHAR(50) NULL,
    City NVARCHAR(50) NULL,
    State NVARCHAR(50) NOT NULL,
    Country NVARCHAR(50) NOT NULL,
    SellerID NVARCHAR(50) NOT NULL,

    CONSTRAINT PK_Orders
        PRIMARY KEY (OrderID)
);

-- نقل بيانات الطلبات من Amazon_Data إلى Orders
INSERT INTO dbo.Orders
(
    OrderID,
    OrderDate,
    CustomerID,
    ProductID,
    Quantity,
    UnitPrice,
    Discount,
    Tax,
    ShippingCost,
    TotalAmount,
    PaymentMethod,
    OrderStatus,
    City,
    State,
    Country,
    SellerID
)
SELECT
    OrderID,
    OrderDate,
    CustomerID,
    ProductID,
    Quantity,
    UnitPrice,
    Discount,
    Tax,
    ShippingCost,
    TotalAmount,
    PaymentMethod,
    OrderStatus,
    City,
    State,
    Country,
    SellerID
FROM dbo.Amazon_Data;


        -----ربط الجداول مع بعض------

-- ربط CustomerID في Orders بـ CustomerID في Customers
ALTER TABLE Orders
ADD CONSTRAINT FK_Orders_Customers
FOREIGN KEY (CustomerID)
REFERENCES Customers(CustomerID);

-- ربط ProductID في Orders بـ ProductID في Products
ALTER TABLE Orders
ADD CONSTRAINT FK_Orders_Products
FOREIGN KEY (ProductID)
REFERENCES Products(ProductID);

-- عرض الـ Foreign Keys الموجودة في Orders
SELECT
    name AS ForeignKeyName
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('dbo.Orders');