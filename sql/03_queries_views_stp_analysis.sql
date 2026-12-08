-- PROJECT: Data Management for Business Analytics Project
-- DESCRIPTION: Comprehensive SQL Script for Core Operations & STP Analytics

-- ORGANIZATION: Pharma Global Ltd.
-- 1. CREATE STATEMENT (View with explicit STP vs Non-STP separation)
-- BUSINESS INTENT: Creates a clean virtual table that explicitly labels each 
-- invoice as 'STP' or 'Non-STP', making it ideal for visual reporting and dashboards.

-- [ I AM USING DROP BELOW FOR MY USAGE AS I AM REPEETING THIS PROCESS]
DROP VIEW IF EXISTS vw_invoice_stp_status;

CREATE VIEW vw_invoice_stp_status AS
SELECT 
    i.InvoiceNumber,
    i.InvoiceDate,
    i.Amount,
    i.ProcessingStatus,
    CASE 
        WHEN ie.ExceptionID IS NULL THEN 'STP'
        ELSE 'Non-STP'
    END AS STP_Category,
    ie.ExceptionType
FROM INVOICE i
LEFT JOIN INVOICE_EXCEPTION ie ON i.InvoiceNumber = ie.InvoiceNumber;

SELECT * 
FROM vw_invoice_stp_status;

SELECT 
    STP_Category,
    COUNT(*) AS TotalInvoices
FROM vw_invoice_stp_status
GROUP BY STP_Category;

-- 2. INSERT STATEMENT (Batch Insertion of New Transactions)
-- BUSINESS INTENT: Simulates the arrival of new global supply chain data, 
-- inserting new active suppliers and clean invoices designed for automated processing.

-- Onboarding of new global suppliers
INSERT INTO SUPPLIER (SupplierID, SupplierName, Country, ContactInfo, TaxNumber, PaymentTerms, Status) VALUES 
(521, 'BioGlobal Innovations Ltd.', 'Ireland', 'info@bioglobal.ie', 'IE987654321', 'Net 30', 'Active'),
(522, 'Nordic Pharma Logistics', 'Sweden', 'contact@nordicpharma.se', 'SE556677889', 'Net 45', 'Active'),
(523, 'Apex Medical Supply Corp', 'USA', 'support@apexmed.us', 'US112233445', 'Net 30', 'Active');

-- Insertion of new associated invoices
INSERT INTO INVOICE (InvoiceNumber, InvoiceDate, ReceivedDate, DueDate, Amount, ProcessingStatus, SupplierID, PONumber) VALUES 
(80043, '2026-11-04', '2026-11-04', '2026-12-04', 12500.00, 'Validated', 501, 10001),
(80044, '2026-11-04', '2026-11-04', '2026-12-04', 28400.50, 'Validated', 521, 10002),
(80045, '2026-11-05', '2026-11-05', '2026-12-05', 15600.00, 'Validated', 522, 10003);

SELECT
    InvoiceNumber,
    SupplierID,
    Amount,
    ProcessingStatus
FROM INVOICE;


-- 3. SELECT STATEMENT (Business Analytics KPI Reporting)
-- BUSINESS INTENT: Calculates the global Straight-Through Processing (STP) rate 
-- percentage by evaluating the ratio of exception-free invoices to total volume.

SELECT 
    COUNT(DISTINCT i.InvoiceNumber) AS TotalInvoicesProcessed,
    SUM(CASE WHEN ie.ExceptionID IS NULL THEN 1 ELSE 0 END) AS STPSuccessCount,
    SUM(CASE WHEN ie.ExceptionID IS NOT NULL THEN 1 ELSE 0 END) AS ExceptionCount,
    ROUND(
        (SUM(CASE WHEN ie.ExceptionID IS NULL THEN 1 ELSE 0 END) * 100.0) / COUNT(DISTINCT i.InvoiceNumber), 
        2
    ) AS STPRatePercentage
FROM INVOICE i
LEFT JOIN INVOICE_EXCEPTION ie ON i.InvoiceNumber = ie.InvoiceNumber;


-- 4. UPDATE STATEMENT (Compliance Resolution & Audit Trail)
-- BUSINESS INTENT: Updates a specific invoice exception status to 'Resolved' 
-- and appends a formal audit comment, enabling the transaction to clear compliance.

UPDATE INVOICE_EXCEPTION 
SET ResolutionStatus = 'Resolved', 
    Description = CONCAT(Description, ' [Audit: Cleared via automated compliance check on 2026-11-04.]') 
WHERE ExceptionID = 9001 AND ResolutionStatus = 'Open';
SELECT * FROM INVOICE_EXCEPTION 
WHERE ExceptionID = 9001;

-- 5. DELETE STATEMENT & VERIFICATION (Data Cleaning & Proof of Deletion)
-- BUSINESS INTENT: Performs operational data cleaning by purging historical, 
-- resolved exception logs, and immediately queries the table to verify the results.

-- I used the SQL_SAFE_UPDATES control to temporarily bypass the MySQL restriction on updates/deletions that lack a primary key.
SET SQL_SAFE_UPDATES = 0;
-- Delete exceptions that have already been resolved
DELETE FROM INVOICE_EXCEPTION 
WHERE ResolutionStatus = 'Resolved';
SET SQL_SAFE_UPDATES = 1;

-- VERIFICATION QUERY: Displays remaining records to prove successful deletion
SELECT
    ExceptionID,
    InvoiceNumber,
    ExceptionType,
    ResolutionStatus
FROM INVOICE_EXCEPTION;

-- 6. ANALYTICAL QUERY
-- Total Invoice Value by Supplier for extra analysis
-- BUSINESS PURPOSE: Calculates total spending with each supplier.

SELECT
    s.SupplierID,
    s.SupplierName,
    SUM(i.Amount) AS TotalInvoiceValue
FROM SUPPLIER s
INNER JOIN INVOICE i
    ON s.SupplierID = i.SupplierID
GROUP BY s.SupplierID, s.SupplierName
ORDER BY TotalInvoiceValue DESC;

-- 7. ANALYTICAL QUERY
-- Purchase Order Activity by Department
-- BUSINESS PURPOSE: Summarizes purchasing activity across departments.
SELECT
    d.DepartmentName,
    COUNT(po.PONumber) AS TotalPurchaseOrders,
    SUM(po.TotalAmount) AS TotalPOValue
FROM DEPARTMENT d
INNER JOIN PURCHASE_ORDER po
    ON d.DepartmentID = po.DepartmentID
GROUP BY d.DepartmentName
ORDER BY TotalPOValue DESC;

-- 8. ANALYTICAL QUERY
-- Outstanding Supplier Exposure
-- BUSINESS PURPOSE: Identifies the value of invoices that are still pending processing.
SELECT
    s.SupplierName,
    SUM(i.Amount) AS OutstandingAmount
FROM SUPPLIER s
INNER JOIN INVOICE i
    ON s.SupplierID = i.SupplierID
WHERE i.ProcessingStatus = 'Pending'
GROUP BY s.SupplierName
ORDER BY OutstandingAmount DESC;