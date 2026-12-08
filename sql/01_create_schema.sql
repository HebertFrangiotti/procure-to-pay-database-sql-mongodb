-- Project: Data Management for Business Analytics Project (Part 2)
-- Deliverable 2: SQL Database Schema Creation Script


-- [ I AM USING THE PROCESS BELOW, AS I AM REPEATING THIS PROCESS SEVERAL TIMES TO TEST IT ALONGSIDE OTHER STAGES OF THE PROJECT ]
DROP TABLE IF EXISTS PAYMENT_ALLOCATION;
DROP TABLE IF EXISTS PAYMENT;
DROP TABLE IF EXISTS INVOICE_EXCEPTION;
DROP TABLE IF EXISTS INVOICE;
DROP TABLE IF EXISTS PURCHASE_ORDER;
DROP TABLE IF EXISTS SUPPLIER;
DROP TABLE IF EXISTS EMPLOYEE;
DROP TABLE IF EXISTS DEPARTMENT;


CREATE DATABASE IF NOT EXISTS pharma_global_db;
USE pharma_global_db;

-- Organization: Pharma Global Ltd.
-- 1. CREATING DEPARTMENT TABLE
CREATE TABLE DEPARTMENT (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);

-- 2. EMPLOYEE TABLE
CREATE TABLE EMPLOYEE (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    CONSTRAINT FK_Employee_Department FOREIGN KEY (DepartmentID) 
        REFERENCES DEPARTMENT(DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 3. SUPPLIER TABLE
CREATE TABLE SUPPLIER (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(150) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    ContactInfo VARCHAR(100),
    TaxNumber VARCHAR(50) UNIQUE NOT NULL,
    PaymentTerms VARCHAR(50) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    -- Value Constraint: Allowed supplier status values
    CONSTRAINT CHK_Supplier_Status CHECK (Status IN ('Active', 'Inactive', 'Suspended'))
);

-- 4. PURCHASE_ORDER TABLE
CREATE TABLE PURCHASE_ORDER (
    PONumber INT PRIMARY KEY,
    CreationDate DATE NOT NULL,
    TotalAmount DECIMAL(12,2) NOT NULL,
    Status VARCHAR(30) NOT NULL,
    SupplierID INT NOT NULL,
    DepartmentID INT NOT NULL,
    EmployeeID INT NOT NULL,
    -- Foreign Key Constraints
    CONSTRAINT FK_PO_Supplier FOREIGN KEY (SupplierID) REFERENCES SUPPLIER(SupplierID),
    CONSTRAINT FK_PO_Department FOREIGN KEY (DepartmentID) REFERENCES DEPARTMENT(DepartmentID),
    CONSTRAINT FK_PO_Employee FOREIGN KEY (EmployeeID) REFERENCES EMPLOYEE(EmployeeID),
    -- Range Constraint: Total amount must be positive
    CONSTRAINT CHK_PO_TotalAmount CHECK (TotalAmount > 0),
    -- Value Constraint: Allowed purchase order status values
    CONSTRAINT CHK_PO_Status CHECK (Status IN ('Draft', 'Approved', 'Sent', 'Closed', 'Cancelled'))
);

-- 5. INVOICE TABLE
CREATE TABLE INVOICE (
    InvoiceNumber INT PRIMARY KEY,
    InvoiceDate DATE NOT NULL,
    ReceivedDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    ProcessingStatus VARCHAR(30) NOT NULL,
    SupplierID INT NOT NULL,
    PONumber INT NULL, -- Allows non-PO based invoices as per business rules
    -- Foreign Key Constraints
    CONSTRAINT FK_Invoice_Supplier FOREIGN KEY (SupplierID) REFERENCES SUPPLIER(SupplierID),
    CONSTRAINT FK_Invoice_PO FOREIGN KEY (PONumber) REFERENCES PURCHASE_ORDER(PONumber),
    -- Range Constraints: Amount > 0 and logical date sequencing
    CONSTRAINT CHK_Invoice_Amount CHECK (Amount > 0),
    CONSTRAINT CHK_Invoice_Dates CHECK (DueDate >= InvoiceDate AND ReceivedDate >= InvoiceDate),
    -- Value Constraint: Allowed processing status values
    CONSTRAINT CHK_Invoice_Status CHECK (ProcessingStatus IN ('Pending', 'Validated', 'Approved', 'Paid', 'Exception'))
);

-- 6. INVOICE_EXCEPTION TABLE
CREATE TABLE INVOICE_EXCEPTION (
    ExceptionID INT PRIMARY KEY,
    InvoiceNumber INT NOT NULL,
    ExceptionType VARCHAR(50) NOT NULL,
    Description TEXT,
    ResolutionStatus VARCHAR(30) NOT NULL,
    -- Foreign Key Constraint
    CONSTRAINT FK_Exception_Invoice FOREIGN KEY (InvoiceNumber) REFERENCES INVOICE(InvoiceNumber) ON DELETE CASCADE,
    -- Value Constraints: Allowed exception types and resolution statuses
    CONSTRAINT CHK_Exception_Type CHECK (ExceptionType IN (
        'Missing PO', 'Price Mismatch', 'Quantity Mismatch', 
        'Duplicate Invoice', 'Missing Goods Receipt', 'Incomplete Supplier Info'
    )),
    CONSTRAINT CHK_Exception_Resolution CHECK (ResolutionStatus IN ('Open', 'In Review', 'Resolved'))
);

-- 7. PAYMENT TABLE
CREATE TABLE PAYMENT (
    PaymentID INT PRIMARY KEY,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    Method VARCHAR(30) NOT NULL,
    Status VARCHAR(30) NOT NULL,
    -- Range Constraint: Payment amount must be positive
    CONSTRAINT CHK_Payment_Amount CHECK (Amount > 0),
    -- Value Constraints: Allowed payment methods and statuses
    CONSTRAINT CHK_Payment_Method CHECK (Method IN ('Bank Transfer', 'Check', 'Credit Card', 'Wire Transfer')),
    CONSTRAINT CHK_Payment_Status CHECK (Status IN ('Pending', 'Completed', 'Failed', 'Cancelled'))
);

-- 8. PAYMENT_ALLOCATION TABLE (Associative table for N:M Payment-Invoice)
CREATE TABLE PAYMENT_ALLOCATION (
    PaymentID INT,
    InvoiceNumber INT,
    AllocatedAmount DECIMAL(12,2) NOT NULL,
    -- Composite Primary Key
    CONSTRAINT PK_PaymentAllocation PRIMARY KEY (PaymentID, InvoiceNumber),
    -- Foreign Key Constraints
    CONSTRAINT FK_Alloc_Payment FOREIGN KEY (PaymentID) REFERENCES PAYMENT(PaymentID),
    CONSTRAINT FK_Alloc_Invoice FOREIGN KEY (InvoiceNumber) REFERENCES INVOICE(InvoiceNumber),
    -- Range Constraint: Allocated amount must be positive
    CONSTRAINT CHK_Alloc_Amount CHECK (AllocatedAmount > 0)
);


