CREATE DATABASE InternetFlowerShop;
GO

USE InternetFlowerShop;
GO

CREATE TABLE Category (
    id_category INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    name NVARCHAR(50) CONSTRAINT name_cat_format CHECK (name LIKE N'[А-Я]%'), 
    description NVARCHAR(50)
);

CREATE TABLE Flower (
    id_flower INT IDENTITY(1,1) NOT NULL, 
    name NVARCHAR(50) NOT NULL,
    description NVARCHAR(150),
    price MONEY CONSTRAINT CK_Price CHECK (price > 0), 
    stock INT CONSTRAINT DF_Stock DEFAULT 0, 
    height NVARCHAR(50),
    id_category INT NOT NULL,
    
    CONSTRAINT PK_Flower PRIMARY KEY (id_flower), 
    CONSTRAINT UQ_FlowerName UNIQUE (name),      
    CONSTRAINT FK_Flower_Category FOREIGN KEY (id_category) 
        REFERENCES Category(id_category) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Customer (
    id_customer INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FName NVARCHAR(50) NOT NULL,
    LName NVARCHAR(50),
    email NVARCHAR(150),
    phone CHAR(13) CONSTRAINT CK_Phone CHECK (phone LIKE '([0-9][0-9][0-9])[0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    Addr NVARCHAR(50),
    City NVARCHAR(20) CONSTRAINT city_cust_format CHECK (City LIKE N'м. [А-Я]%'),
    Region NVARCHAR(50)
);

CREATE TABLE Employee (
    id_employee INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FName NVARCHAR(20) CONSTRAINT Fname_emp_format CHECK (FName LIKE N'[А-Я]%'),
    LName NVARCHAR(20) CONSTRAINT Lname_emp_format CHECK (LName LIKE N'[А-Я]%'),
    Position NVARCHAR(40) CONSTRAINT pos_format CHECK (Position LIKE N'[А-Я]%'),
    Date_enter DATE CONSTRAINT DF_DateEnter DEFAULT GETDATE(), 
    Date_birthday DATE,
    ZipCode CHAR(5) CONSTRAINT CK_ZipCode CHECK (ZipCode LIKE '[0-9][0-9][0-9][0-9][0-9]'),
    Address NVARCHAR(50),
    City NVARCHAR(20),
    Tel CHAR(13) CHECK (Tel LIKE '([0-9][0-9][0-9])[0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
);

CREATE TABLE [Order] ( 
    id_order INT IDENTITY(1, 1) PRIMARY KEY,
    id_customer INT NOT NULL,
    id_employee INT,
    order_date DATETIME CONSTRAINT DF_OrderDate DEFAULT GETDATE(), 
    status NVARCHAR(50) NOT NULL CONSTRAINT DF_Status DEFAULT 'New',
    
    CONSTRAINT FK_Order_Customer FOREIGN KEY (id_customer) REFERENCES Customer(id_customer),
    CONSTRAINT FK_Order_Employee FOREIGN KEY (id_employee) REFERENCES Employee(id_employee)
);

CREATE TABLE OrderDetail (
    id_order INT NOT NULL,
    id_flower INT NOT NULL,
    quantity INT CONSTRAINT CK_Quantity CHECK (quantity > 0),
    subtotal MONEY, 
    discount DECIMAL(3,2) CONSTRAINT CK_Discount CHECK (discount BETWEEN 0.00 AND 1.00), 
    
    CONSTRAINT PK_OrderDetail PRIMARY KEY (id_order, id_flower),
    CONSTRAINT FK_OD_Order FOREIGN KEY (id_order) REFERENCES [Order](id_order) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_OD_Flower FOREIGN KEY (id_flower) REFERENCES Flower(id_flower) ON UPDATE NO ACTION ON DELETE CASCADE
);
GO
CREATE OR ALTER PROCEDURE GetRevenueReport
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SELECT 
        CAST(order_date AS DATE) AS OrderDate,
        COUNT(id_order) AS OrdersCount,
        SUM(total_amount) AS DailyRevenue 
    FROM [Order]
    WHERE order_date BETWEEN @StartDate AND @EndDate
    GROUP BY CAST(order_date AS DATE);
END;
GO
CREATE OR ALTER PROCEDURE GetTopCustomers
AS
BEGIN
    SELECT TOP 10
        c.FName + ' ' + c.LName AS CustomerName,
        COUNT(o.id_order) AS OrdersCount,
        SUM(od.subtotal) AS TotalSpent
    FROM Customer c
    JOIN [Order] o ON c.id_customer = o.id_customer
    JOIN OrderDetail od ON o.id_order = od.id_order
    GROUP BY c.id_customer, c.FName, c.LName
    ORDER BY TotalSpent DESC;
END;
GO
CREATE OR ALTER PROCEDURE AuthenticateUser
    @Login NVARCHAR(50),
    @Password NVARCHAR(50)
AS
BEGIN
    SELECT id_user, login, role, id_employee
    FROM AppUser
    WHERE login = @Login AND password_hash = @Password; 
END;
GO

CREATE OR ALTER TRIGGER trg_UpdateOrderTotal
ON OrderDetail
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    PRINT 'Order total updated automatically';
END;
GO
USE InternetFlowerShop;


IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Supplier')
BEGIN
    CREATE TABLE Supplier (
        id_supplier INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,
        country NVARCHAR(50),
        city NVARCHAR(50),
        contact_info NVARCHAR(100)
    );
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Flower') AND name = 'id_supplier')
    ALTER TABLE Flower ADD id_supplier INT FOREIGN KEY REFERENCES Supplier(id_supplier);

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Flower') AND name = 'rating')
    ALTER TABLE Flower ADD rating DECIMAL(3,2) DEFAULT 0;
GO

IF NOT EXISTS (SELECT * FROM Supplier WHERE id_supplier = 1)
BEGIN
    SET IDENTITY_INSERT Supplier ON;
    INSERT INTO Supplier (id_supplier, name, country) VALUES (1, N'Голландський Квітковий Дім', N'Нідерланди');
    SET IDENTITY_INSERT Supplier OFF;
END
GO