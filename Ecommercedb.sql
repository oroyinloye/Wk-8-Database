-- Create the database
CREATE DATABASE ECommerceDB;
USE ECommerceDB;

-- Customers table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    Price DECIMAL(10,2) NOT NULL,
    Description TEXT,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Inventory table (One-to-One with Products)
CREATE TABLE Inventory (
    ProductID INT PRIMARY KEY,
    Quantity INT NOT NULL DEFAULT 0,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- OrderItems table (Many-to-Many between Orders and Products)
CREATE TABLE OrderItems (
    OrderItemID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Payments table (One-to-One with Orders)
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT UNIQUE NOT NULL,
    PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Amount DECIMAL(10,2) NOT NULL,
    Method VARCHAR(50),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Sample data for Customers
INSERT INTO Customers (FirstName, LastName, Email, Phone) VALUES
('Alice', 'Walker', 'alice@example.com', '08012345678'),
('Bob', 'Smith', 'bob@example.com', '08023456789');

-- Sample data for Products
INSERT INTO Products (Name, SKU, Price, Description) VALUES
('Wireless Mouse', 'WM123', 25.99, 'Ergonomic wireless mouse'),
('Mechanical Keyboard', 'MK456', 79.99, 'RGB mechanical keyboard');

-- Sample data for Inventory
INSERT INTO Inventory (ProductID, Quantity) VALUES
(1, 100),
(2, 50);

-- Sample Orders
INSERT INTO Orders (CustomerID, Status) VALUES
(1, 'Confirmed'),
(2, 'Pending');

-- Sample OrderItems
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 2, 25.99),
(1, 2, 1, 79.99),
(2, 1, 1, 25.99);

-- Sample Payments
INSERT INTO Payments (OrderID, Amount, Method) VALUES
(1, 131.97, 'Credit Card');

-- Stored Procedure: Place an Order
DELIMITER //
CREATE PROCEDURE PlaceOrder (
    IN custID INT,
    IN prodID INT,
    IN qty INT
)
BEGIN
    DECLARE unit DECIMAL(10,2);
    DECLARE total DECIMAL(10,2);

    -- Get product price
    SELECT Price INTO unit FROM Products WHERE ProductID = prodID;

    -- Calculate total
    SET total = unit * qty;

    -- Create order
    INSERT INTO Orders (CustomerID, Status) VALUES (custID, 'Confirmed');
    SET @orderID = LAST_INSERT_ID();

    -- Add order item
    INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
    VALUES (@orderID, prodID, qty, unit);

    -- Update inventory
    UPDATE Inventory SET Quantity = Quantity - qty WHERE ProductID = prodID;

    -- Record payment
    INSERT INTO Payments (OrderID, Amount, Method) VALUES (@orderID, total, 'Online');
END;
//
DELIMITER ;

-- Stored Procedure: Update Inventory
DELIMITER //
CREATE PROCEDURE UpdateInventory (
    IN prodID INT,
    IN newQty INT
)
BEGIN
    UPDATE Inventory SET Quantity = newQty WHERE ProductID = prodID;
END;
//
DELIMITER ;
