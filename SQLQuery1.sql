USE InternetFlowerShop;
GO

CREATE OR ALTER PROCEDURE lab6_proc1
    @EmpName NVARCHAR(50) = N'Віталій'
AS
BEGIN
    SELECT 
        f.name AS FlowerName,
        (od.quantity * od.subtotal) AS TotalValue,
        e.FName,
        e.LName
    FROM Employee e
    INNER JOIN [Order] o ON e.id_employee = o.id_employee
    INNER JOIN OrderDetail od ON o.id_order = od.id_order
    INNER JOIN Flower f ON od.id_flower = f.id_flower
    WHERE e.FName = @EmpName;
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc2
AS
BEGIN
    UPDATE Flower 
    SET price = price * 0.9
    WHERE id_category IN (SELECT id_category FROM Category WHERE name = N'Троянди');
    
    PRINT N'Ціни на всі знайдені категорії троянд знижено на 10%';
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc3 
    @ClientName NVARCHAR(50)
AS
BEGIN
    SELECT 
        f.name AS FlowerName,
        od.subtotal AS vartist,
        c.FName + ' ' + c.LName AS Client
    FROM Customer c
    INNER JOIN [Order] o ON c.id_customer = o.id_customer
    INNER JOIN OrderDetail od ON o.id_order = od.id_order
    INNER JOIN Flower f ON od.id_flower = f.id_flower
    WHERE c.LName = @ClientName;
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc4
    @stock_val INT,       
    @percent FLOAT       
AS
BEGIN
    UPDATE Flower 
    SET price = price * (1 - @percent)
    WHERE stock = @stock_val;
    
    PRINT N'Ціни оновлено для товарів із запасом ' + CAST(@stock_val AS NVARCHAR(10));
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc5
    @flower_name NVARCHAR(50) = N'Троянда Ель Торо',
    @percent FLOAT = 0.1
AS
BEGIN
    UPDATE Flower 
    SET price = price * (1 - @percent)
    WHERE name = @flower_name;
    
    PRINT N'Ціну на ' + @flower_name + N' знижено.';
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc6 
    @m INT,
    @s MONEY OUTPUT
AS
BEGIN
    SELECT @s = SUM(subtotal)
    FROM OrderDetail od
    INNER JOIN [Order] o ON od.id_order = o.id_order
    WHERE MONTH(o.order_date) = @m;
END;
GO

CREATE OR ALTER PROCEDURE lab6_subproc7
    @city_out NVARCHAR(50) OUTPUT,
    @client_name NVARCHAR(50)
AS
BEGIN
    SELECT @city_out = City 
    FROM Customer 
    WHERE LName = @client_name;
END;
GO

CREATE OR ALTER PROCEDURE lab6_proc7
    @total_count INT OUTPUT,
    @target_client NVARCHAR(50)
AS
BEGIN
    DECLARE @found_city NVARCHAR(50);

    EXEC lab6_subproc7 @city_out = @found_city OUTPUT, @client_name = @target_client;

    SELECT @total_count = SUM(od.quantity)
    FROM OrderDetail od
    INNER JOIN [Order] o ON od.id_order = o.id_order
    INNER JOIN Customer c ON o.id_customer = c.id_customer
    WHERE c.City = @found_city;

    IF @total_count IS NULL SET @total_count = 0;
END;
GO
CREATE TABLE Supplier (
    id_supplier INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    country NVARCHAR(50),
    city NVARCHAR(50),
    contact_info NVARCHAR(100)
);

CREATE TABLE AppUser (
    id_user INT IDENTITY(1,1) PRIMARY KEY,
    login NVARCHAR(50) UNIQUE NOT NULL,
    password_hash NVARCHAR(255) NOT NULL, -- В реальних системах тут хеш
    role NVARCHAR(20) CONSTRAINT CK_Role CHECK (role IN ('Admin', 'Manager', 'Storekeeper')),
    id_employee INT FOREIGN KEY REFERENCES Employee(id_employee)
);

ALTER TABLE Flower ADD id_supplier INT FOREIGN KEY REFERENCES Supplier(id_supplier);
ALTER TABLE Flower ADD rating DECIMAL(3,2) DEFAULT 0;

CREATE TABLE Review (
    id_review INT IDENTITY(1,1) PRIMARY KEY,
    id_flower INT FOREIGN KEY REFERENCES Flower(id_flower),
    id_customer INT FOREIGN KEY REFERENCES Customer(id_customer),
    review_text NVARCHAR(MAX),
    score INT CONSTRAINT CK_Score CHECK (score BETWEEN 1 AND 5),
    created_at DATETIME DEFAULT GETDATE()
);