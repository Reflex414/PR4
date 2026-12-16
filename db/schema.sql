IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = N'Pr4_Gordov')
BEGIN
    CREATE DATABASE [Pr4_Gordov];
END
GO

USE [Pr4_Gordov];
GO

EXEC sp_MSforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT all";
GO

DROP TABLE IF EXISTS [Reviews];
DROP TABLE IF EXISTS [Favorites];
DROP TABLE IF EXISTS [CartItems];
DROP TABLE IF EXISTS [OrderItems];
DROP TABLE IF EXISTS [Orders];
DROP TABLE IF EXISTS [Products];
DROP TABLE IF EXISTS [PickupPoints];
DROP TABLE IF EXISTS [Categories];
DROP TABLE IF EXISTS [Users];
DROP TABLE IF EXISTS [DeliveryTypes];
DROP TABLE IF EXISTS [OrderStatuses];
DROP TABLE IF EXISTS [Roles];
GO

CREATE TABLE [Roles] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE [OrderStatuses] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE [DeliveryTypes] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE [Categories] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE [PickupPoints] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(150) NOT NULL,
    [Address] NVARCHAR(255) NOT NULL,
    [WorkingHours] NVARCHAR(100) NOT NULL DEFAULT '09:00 - 21:00'
);
GO

CREATE TABLE [Users] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Login] NVARCHAR(100) NOT NULL UNIQUE,
    [PasswordHash] NVARCHAR(255) NOT NULL,
    [RoleId] INT NOT NULL,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_Users_Roles] FOREIGN KEY ([RoleId]) REFERENCES [Roles]([Id])
);
GO

CREATE TABLE [Products] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Title] NVARCHAR(200) NOT NULL,
    [Description] NVARCHAR(MAX) NULL,
    [Price] DECIMAL(10,2) NOT NULL CHECK ([Price] >= 0),
    [CategoryId] INT NOT NULL,
    [ImagePath] NVARCHAR(255) NULL,
    [PackageQuantity] INT NULL CHECK ([PackageQuantity] IS NULL OR [PackageQuantity] > 0),
    [StockQuantity] INT NOT NULL DEFAULT 0 CHECK ([StockQuantity] >= 0),
    [IsAvailable] BIT NOT NULL DEFAULT 1,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([CategoryId]) REFERENCES [Categories]([Id])
);
GO

CREATE TABLE [Orders] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [UserId] INT NOT NULL,
    [OrderDate] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    [StatusId] INT NOT NULL,
    [DeliveryTypeId] INT NOT NULL,
    [DeliveryAddress] NVARCHAR(255) NULL,
    [PickupPointId] INT NULL,
    [TotalCost] DECIMAL(10,2) NOT NULL CHECK ([TotalCost] >= 0),
    CONSTRAINT [FK_Orders_Users] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]),
    CONSTRAINT [FK_Orders_OrderStatuses] FOREIGN KEY ([StatusId]) REFERENCES [OrderStatuses]([Id]),
    CONSTRAINT [FK_Orders_DeliveryTypes] FOREIGN KEY ([DeliveryTypeId]) REFERENCES [DeliveryTypes]([Id]),
    CONSTRAINT [FK_Orders_PickupPoints] FOREIGN KEY ([PickupPointId]) REFERENCES [PickupPoints]([Id])
);
GO

CREATE TABLE [OrderItems] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [OrderId] INT NOT NULL,
    [ProductId] INT NOT NULL,
    [Quantity] INT NOT NULL CHECK ([Quantity] > 0),
    [UnitPrice] DECIMAL(10,2) NOT NULL CHECK ([UnitPrice] >= 0),
    CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Orders]([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_OrderItems_Products] FOREIGN KEY ([ProductId]) REFERENCES [Products]([Id])
);
GO

CREATE TABLE [CartItems] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [UserId] INT NOT NULL,
    [ProductId] INT NOT NULL,
    [Quantity] INT NOT NULL DEFAULT 1 CHECK ([Quantity] > 0),
    [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_CartItems_Users] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_CartItems_Products] FOREIGN KEY ([ProductId]) REFERENCES [Products]([Id]),
    CONSTRAINT [UQ_CartItems_User_Product] UNIQUE ([UserId], [ProductId])
);
GO

CREATE TABLE [Favorites] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [UserId] INT NOT NULL,
    [ProductId] INT NOT NULL,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_Favorites_Users] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_Favorites_Products] FOREIGN KEY ([ProductId]) REFERENCES [Products]([Id]),
    CONSTRAINT [UQ_Favorites_User_Product] UNIQUE ([UserId], [ProductId])
);
GO

CREATE TABLE [Reviews] (
    [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [ProductId] INT NOT NULL,
    [UserId] INT NOT NULL,
    [Rating] INT NOT NULL CHECK ([Rating] BETWEEN 1 AND 5),
    [Comment] NVARCHAR(MAX) NULL,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_Reviews_Products] FOREIGN KEY ([ProductId]) REFERENCES [Products]([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_Reviews_Users] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]),
    CONSTRAINT [UQ_Reviews_User_Product] UNIQUE ([UserId], [ProductId])
);
GO

CREATE NONCLUSTERED INDEX [IX_Products_CategoryId] ON [Products]([CategoryId]);
CREATE NONCLUSTERED INDEX [IX_Products_Price] ON [Products]([Price]);
CREATE NONCLUSTERED INDEX [IX_Orders_UserId] ON [Orders]([UserId]);
CREATE NONCLUSTERED INDEX [IX_OrderItems_OrderId] ON [OrderItems]([OrderId]);
CREATE NONCLUSTERED INDEX [IX_CartItems_UserId] ON [CartItems]([UserId]);
CREATE NONCLUSTERED INDEX [IX_Favorites_UserId] ON [Favorites]([UserId]);
CREATE NONCLUSTERED INDEX [IX_Reviews_ProductId] ON [Reviews]([ProductId]);
GO

INSERT INTO [Roles] ([Name]) VALUES 
(N'Admin'),
(N'User');
GO

INSERT INTO [OrderStatuses] ([Name]) VALUES 
(N'Оформлен'),
(N'В обработке'),
(N'Передан в доставку'),
(N'Готов к выдаче'),
(N'Получен'),
(N'Отменён');
GO

INSERT INTO [DeliveryTypes] ([Name]) VALUES 
(N'Самовывоз из ПВЗ'),
(N'Доставка по адресу');
GO

INSERT INTO [Categories] ([Name]) VALUES 
(N'Электроника и гаджеты'),
(N'Товары для дома'),
(N'Канцелярские товары'),
(N'Повседневные аксессуары');
GO

INSERT INTO [PickupPoints] ([Name], [Address], [WorkingHours]) VALUES 
(N'ПВЗ №1 «Центральный»', N'г. Москва, ул. Садовая, д. 12', N'09:00 - 21:00'),
(N'ПВЗ №2 «Северный»',    N'г. Москва, ул. Лесная, д. 24',  N'10:00 - 22:00'),
(N'ПВЗ №3 «Восточный»',   N'г. Москва, ул. Парковая, д. 8', N'09:00 - 21:00'),
(N'ПВЗ №4 «Западный»',    N'г. Москва, ул. Речная, д. 15',  N'10:00 - 20:00');
GO

-- Тестовые учётные записи:
-- admin   / admin123
-- ivanov  / user123
-- petrova / user123
INSERT INTO [Users] ([Login], [PasswordHash], [RoleId]) VALUES 
(N'admin',   N'AQAAAAEAAYagAAAAEF5F46P0QsrkVT8wg1GvrH/dSNVobhOPaX0bybj5SxwPqWGSeux/rS0yTFhkz0BWvA==', 1),
(N'ivanov',  N'AQAAAAEAAYagAAAAEDgPoBombKhA7p0XrJd7kwKf9kqegYUqwhB6fVfL6mcRZRK3j+KPP2LlWSMIbeGEaw==', 2),
(N'petrova', N'AQAAAAEAAYagAAAAEAc5jQjI3tLOMKUbqsqZbKzE605nmhe76wvTdp96tRxB31XMqybDLJIoBeuVkkZtrA==', 2);
GO

INSERT INTO [Products] ([Title], [Description], [Price], [CategoryId], [ImagePath], [PackageQuantity], [StockQuantity], [IsAvailable]) VALUES 
(N'Беспроводные наушники SoundCore Lite', N'Лёгкие полноразмерные наушники с мягкими амбушюрами и автономностью до 24 часов.', 4290.00, 1, N'headphones.png', NULL, 28, 1),
(N'Беспроводная оптическая мышь Office M1', N'Эргономичная бесшумная мышь с оптическим сенсором 1600 DPI и USB-приёмником.', 1490.00, 1, N'mouse.png', NULL, 40, 1),
(N'Настольная LED-лампа с диммером', N'Складная настольная лампа с плавной регулировкой яркости и цветовой температуры.', 2690.00, 2, N'lamp.png', NULL, 18, 1),
(N'Керамическая кружка 350 мл, бежевая', N'Матовая керамическая кружка нейтрального оттенка с удобной ручкой.', 540.00, 2, N'mug.png', NULL, 35, 1),
(N'Стеклянный заварочный чайник 800 мл', N'Термостойкое боросиликатное стекло со съёмным стальным ситечком.', 1890.00, 2, N'kettle.png', NULL, 22, 1),
(N'Набор гелевых ручек 0.5 мм (6 шт.)', N'Классические чёрные и синие гелевые ручки с плавной подачей чернил.', 320.00, 3, N'pens.png', 6, 65, 1),
(N'Блокнот формата А5 в твёрдой обложке', N'96 листов плотной кремовой бумаги в клетку с закладкой-ляссе.', 450.00, 3, N'notebook.png', NULL, 50, 1),
(N'Городской текстильный рюкзак 18 л', N'Практичный рюкзак из плотной износостойкой ткани с отделением для ноутбука.', 3490.00, 4, N'backpack.png', NULL, 14, 1),
(N'Термобутылка из стали 500 мл', N'Двухстенная термобутылка с герметичной крышкой для горячих и холодных напитков.', 1290.00, 4, N'bottle.png', NULL, 0, 0);
GO

INSERT INTO [Reviews] ([ProductId], [UserId], [Rating], [Comment]) VALUES 
(1, 2, 5, N'Чистый звук и удобная посадка, заряд держат долго.'),
(1, 3, 4, N'Хорошее соотношение цены и качества, рекомендую.'),
(3, 2, 5, N'Приятный мягкий свет, удобно регулируется яркость.'),
(6, 3, 5, N'Пишут мягко и ровно, чернила не размазываются.'),
(8, 2, 4, N'Вместительный и лёгкий рюкзак для повседневных дел.');
GO

INSERT INTO [Orders] ([UserId], [StatusId], [DeliveryTypeId], [DeliveryAddress], [PickupPointId], [TotalCost]) VALUES 
(2, 4, 1, NULL, 1, 4290.00);
INSERT INTO [OrderItems] ([OrderId], [ProductId], [Quantity], [UnitPrice]) VALUES 
(1, 1, 1, 4290.00);

INSERT INTO [Orders] ([UserId], [StatusId], [DeliveryTypeId], [DeliveryAddress], [PickupPointId], [TotalCost]) VALUES 
(3, 1, 2, N'г. Москва, ул. Новая, д. 14, кв. 45', NULL, 3010.00);
INSERT INTO [OrderItems] ([OrderId], [ProductId], [Quantity], [UnitPrice]) VALUES 
(2, 3, 1, 2690.00),
(2, 6, 1, 320.00);

INSERT INTO [CartItems] ([UserId], [ProductId], [Quantity]) VALUES 
(2, 2, 1),
(2, 7, 2);

INSERT INTO [Favorites] ([UserId], [ProductId]) VALUES 
(2, 3),
(2, 5),
(3, 1);
GO
