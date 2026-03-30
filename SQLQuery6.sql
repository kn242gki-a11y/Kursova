USE InternetFlowerShop;
GO

CREATE OR ALTER PROCEDURE GetFlowerStats
AS
BEGIN
    SELECT 
        f.name AS [Назва квітки],
        f.price AS [Ціна],
        f.stock AS [Залишок на складі],
        ISNULL(SUM(od.quantity), 0) AS [Продано шт.],
        ISNULL(SUM(od.subtotal), 0) AS [Загальна виручка]
    FROM Flower f
    LEFT JOIN OrderDetail od ON f.id_flower = od.id_flower
    GROUP BY f.name, f.price, f.stock;
END;
GO
USE InternetFlowerShop;
GO
INSERT INTO [Order] (id_customer, order_date, status) VALUES (1, GETDATE(), 'Completed');

INSERT INTO OrderDetail (id_order, id_flower, quantity, subtotal)
VALUES 
(1, 3, 5, 365.00), 
(1, 4, 10, 400.00);
GO
USE InternetFlowerShop;
GO

IF COL_LENGTH('Flower', 'id_supplier') IS NOT NULL
    ALTER TABLE Flower ALTER COLUMN id_supplier INT NULL;

GO
CREATE OR ALTER PROCEDURE GetFlowerStats
AS
BEGIN
    SELECT name AS [Квітка], price AS [Ціна], stock AS [Залишок],
    (SELECT ISNULL(SUM(quantity), 0) FROM OrderDetail WHERE id_flower = Flower.id_flower) AS [Продано]
    FROM Flower;
END;
GO

IF NOT EXISTS (SELECT * FROM Customer WHERE id_customer = 1)
    INSERT INTO Customer (FName, LName, phone, City) VALUES (N'Марія', N'Квіткова', '0501234567', N'Київ');




USE InternetFlowerShop;
GO

IF OBJECT_ID('Review', 'U') IS NULL
CREATE TABLE Review (
    id_review INT PRIMARY KEY IDENTITY,
    id_flower INT REFERENCES Flower(id_flower) ON DELETE CASCADE,
    review_text NVARCHAR(MAX),
    score INT
);

-- 2. Додаємо дані для перевірки (для квітки, яка вже є в базі)
INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 1 id_flower, N'Дуже гарний букет, стояв два тижні!', 5 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 1 id_flower, N'Квіти свіжі, але доставка запізнилася.', 4 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 3 id_flower, N'Все дуже добре.', 5 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 1 id_flower, N'букет трішки осипався під час доставки.', 3 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 4 id_flower, N'Гарна якість простояла 2 тижні.', 5 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 7 id_flower, N'Дуже гарні квіти.', 5 FROM Flower;

INSERT INTO Review (id_flower, review_text, score)
SELECT TOP 4 id_flower, N'Довга доставка.', 2 FROM Flower
GO


USE InternetFlowerShop;
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Flower') AND name = 'image_data')
    ALTER TABLE Flower ADD image_data VARBINARY(MAX) NULL;
GO


