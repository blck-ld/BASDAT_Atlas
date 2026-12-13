-- Contoh 11 query analitik untuk dijalankan satu per satu di phpMyAdmin.
-- Setiap query memakai semua data pesanan Shipped (tanpa filter negara/kategori).
USE classicmodels;

-- 01_kpi
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT COALESCE(SUM(line_total), 0) AS total_value,
               COUNT(DISTINCT orderNumber) AS orders,
               COUNT(DISTINCT customerNumber) AS customers,
               COALESCE(SUM(quantityOrdered), 0) AS units
        FROM fact;

-- 02_trend_bulanan
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT DATE_FORMAT(orderDate, '%Y-%m') AS periode,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY DATE_FORMAT(orderDate, '%Y-%m')
        ORDER BY periode;

-- 03_per_kategori
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT productLine, SUM(line_total) AS nilai,
               SUM(quantityOrdered) AS unit
        FROM fact
        GROUP BY productLine
        ORDER BY nilai DESC;

-- 04_per_negara
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT country, SUM(line_total) AS nilai,
               COUNT(DISTINCT orderNumber) AS orders
        FROM fact
        GROUP BY country
        ORDER BY nilai DESC;

-- 05_produk_terlaris
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT productName, SUM(quantityOrdered) AS unit,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY productCode, productName
        ORDER BY unit DESC, nilai DESC
        LIMIT 10;

-- 06_pelanggan_teratas
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT customerNumber, customerName,
               COUNT(DISTINCT orderNumber) AS orders,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY customerNumber, customerName
        ORDER BY nilai DESC
        LIMIT 10;

-- 07_per_skala
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT productScale, SUM(line_total) AS nilai,
               SUM(quantityOrdered) AS unit
        FROM fact
        GROUP BY productScale
        ORDER BY nilai DESC;

-- 08_per_tahun
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT YEAR(orderDate) AS tahun,
               SUM(line_total) AS nilai,
               COUNT(DISTINCT orderNumber) AS orders
        FROM fact
        GROUP BY YEAR(orderDate)
        ORDER BY tahun;

-- 09_pesanan_per_negara
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT country, COUNT(DISTINCT orderNumber) AS jumlah_pesanan
        FROM fact
        GROUP BY country
        HAVING COUNT(DISTINCT orderNumber) >= 1
        ORDER BY jumlah_pesanan DESC, country
        LIMIT 10;

-- 10_vendor_teratas
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT productVendor, SUM(line_total) AS nilai
        FROM fact
        GROUP BY productVendor
        ORDER BY nilai DESC
        LIMIT 10;

-- 11_tabel_detail
WITH fact AS (
    SELECT
        o.orderNumber, o.orderDate, c.customerNumber, c.customerName,
        c.country, p.productCode, p.productName, p.productLine,
        p.productScale, p.productVendor,
        od.quantityOrdered, od.priceEach,
        od.quantityOrdered * od.priceEach AS line_total
    FROM orders AS o
    JOIN orderdetails AS od ON od.orderNumber = o.orderNumber
    JOIN products AS p ON p.productCode = od.productCode
    JOIN customers AS c ON c.customerNumber = o.customerNumber
    WHERE o.status = 'Shipped'
      AND o.orderDate BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR c.country = NULL)
      AND (NULL IS NULL OR p.productLine = NULL)
)

        SELECT orderNumber, orderDate, customerName, country,
               productName, productLine, quantityOrdered,
               priceEach, line_total
        FROM fact
        ORDER BY orderDate DESC, orderNumber DESC
        LIMIT 1000;

