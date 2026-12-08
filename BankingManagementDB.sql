-- Banking Management Database | Microsoft SQL Server
-- Educational demo only. All sample customers, employees, and transactions are fictional.
IF DB_ID(N'BankingManagementDB') IS NULL CREATE DATABASE BankingManagementDB;
GO
USE BankingManagementDB;
GO

-- Drop child tables before parent tables to allow re-running this script.
IF OBJECT_ID(N'dbo.Transactions', N'U') IS NOT NULL DROP TABLE dbo.Transactions;
IF OBJECT_ID(N'dbo.Accounts', N'U') IS NOT NULL DROP TABLE dbo.Accounts;
IF OBJECT_ID(N'dbo.Employees', N'U') IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID(N'dbo.Customers', N'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID(N'dbo.Branches', N'U') IS NOT NULL DROP TABLE dbo.Branches;
GO

CREATE TABLE dbo.Branches (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName NVARCHAR(120) NOT NULL,
    City NVARCHAR(80) NOT NULL,
    Phone NVARCHAR(20) NULL
);

CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Email NVARCHAR(150) NULL UNIQUE,
    Phone NVARCHAR(20) NULL,
    Address NVARCHAR(200) NULL,
    CreatedAt DATE NOT NULL DEFAULT CONVERT(DATE, GETDATE())
);

CREATE TABLE dbo.Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    BranchID INT NOT NULL,
    FullName NVARCHAR(120) NOT NULL,
    JobTitle NVARCHAR(80) NOT NULL,
    HireDate DATE NOT NULL,
    CONSTRAINT FK_Employees_Branches FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID)
);

CREATE TABLE dbo.Accounts (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    AccountNumber VARCHAR(20) NOT NULL UNIQUE,
    AccountType NVARCHAR(20) NOT NULL
        CHECK (AccountType IN (N'Savings', N'Current')),
    Balance DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (Balance >= 0),
    OpenDate DATE NOT NULL DEFAULT CONVERT(DATE, GETDATE()),
    AccountStatus NVARCHAR(15) NOT NULL DEFAULT N'Active'
        CHECK (AccountStatus IN (N'Active', N'Closed', N'Frozen')),
    CONSTRAINT FK_Accounts_Customers FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Accounts_Branches FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID)
);

CREATE TABLE dbo.Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionType NVARCHAR(15) NOT NULL
        CHECK (TransactionType IN (N'Deposit', N'Withdrawal', N'Transfer')),
    Amount DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    TransactionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Description NVARCHAR(200) NULL,
    CONSTRAINT FK_Transactions_Accounts FOREIGN KEY (AccountID)
        REFERENCES dbo.Accounts(AccountID)
);
GO

INSERT INTO dbo.Branches (BranchName, City, Phone) VALUES
(N'Downtown Branch', N'Alexandria', '0300000101'),
(N'Smouha Branch', N'Alexandria', '0300000102'),
(N'Mansoura Branch', N'Mansoura', '0500000103');

INSERT INTO dbo.Customers (FullName, Email, Phone, Address) VALUES
(N'Ahmed Hassan', N'ahmed.customer@example.com', '01000000301', N'Alexandria'),
(N'Mona Ali', N'mona.customer@example.com', '01000000302', N'Alexandria'),
(N'Omar Samir', N'omar.customer@example.com', '01000000303', N'Mansoura'),
(N'Farah Mostafa', N'farah.customer@example.com', '01000000304', N'Alexandria');

INSERT INTO dbo.Employees (BranchID, FullName, JobTitle, HireDate) VALUES
(1, N'Sara Ibrahim', N'Branch Manager', '2021-04-01'),
(1, N'Karim Nabil', N'Customer Service Officer', '2023-06-15'),
(2, N'Mariam Adel', N'Account Officer', '2022-09-10'),
(3, N'Hany Fawzy', N'Teller', '2024-01-20');

INSERT INTO dbo.Accounts
    (CustomerID, BranchID, AccountNumber, AccountType, Balance, OpenDate, AccountStatus)
VALUES
(1, 1, 'DEMO100001', N'Savings', 12500.00, '2024-01-10', N'Active'),
(2, 2, 'DEMO100002', N'Current', 8300.50, '2024-03-18', N'Active'),
(3, 3, 'DEMO100003', N'Savings', 22000.00, '2023-11-05', N'Active'),
(4, 1, 'DEMO100004', N'Savings', 4500.75, '2025-02-14', N'Frozen');

INSERT INTO dbo.Transactions
    (AccountID, TransactionType, Amount, TransactionDate, Description)
VALUES
(1, N'Deposit', 2000.00, '2026-12-01T10:15:00', N'Demo cash deposit'),
(1, N'Withdrawal', 500.00, '2026-12-02T12:30:00', N'Demo ATM withdrawal'),
(2, N'Deposit', 1500.00, '2026-12-03T09:45:00', N'Demo account deposit'),
(3, N'Transfer', 750.00, '2026-12-04T14:20:00', N'Demo transfer record'),
(4, N'Deposit', 300.00, '2026-12-05T11:00:00', N'Demo deposit');
GO

-- Example 1: Show accounts with customer and branch details.
SELECT a.AccountNumber, c.FullName AS CustomerName, a.AccountType,
       a.Balance, a.AccountStatus, b.BranchName
FROM dbo.Accounts AS a
JOIN dbo.Customers AS c ON a.CustomerID = c.CustomerID
JOIN dbo.Branches AS b ON a.BranchID = b.BranchID
ORDER BY c.FullName;

-- Example 2: List transactions for each account.
SELECT t.TransactionID, a.AccountNumber, c.FullName AS CustomerName,
       t.TransactionType, t.Amount, t.TransactionDate
FROM dbo.Transactions AS t
JOIN dbo.Accounts AS a ON t.AccountID = a.AccountID
JOIN dbo.Customers AS c ON a.CustomerID = c.CustomerID
ORDER BY t.TransactionDate DESC;

-- Example 3: Total number of accounts per branch.
SELECT b.BranchName, COUNT(a.AccountID) AS AccountCount
FROM dbo.Branches AS b
LEFT JOIN dbo.Accounts AS a ON b.BranchID = a.BranchID
GROUP BY b.BranchName
ORDER BY b.BranchName;

-- Example 4: Total balance by account type.
SELECT AccountType, SUM(Balance) AS TotalBalance
FROM dbo.Accounts
GROUP BY AccountType;

-- Example 5: Employees and their branch.
SELECT e.FullName, e.JobTitle, b.BranchName, b.City
FROM dbo.Employees AS e
JOIN dbo.Branches AS b ON e.BranchID = b.BranchID;
