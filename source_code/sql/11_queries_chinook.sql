-- 11 query SQL Chinook untuk dijalankan satu per satu di phpMyAdmin.
-- Sama dengan logika dashboard tanpa filter tambahan.
USE chinook;

-- 01_kpi

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT COALESCE(SUM(line_total), 0) AS revenue,
               COUNT(DISTINCT invoice_id) AS invoices,
               COUNT(DISTINCT customer_id) AS customers,
               COALESCE(SUM(quantity), 0) AS units
        FROM fact;

-- 02_trend_bulanan

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT DATE_FORMAT(invoice_date, '%Y-%m') AS periode,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
        ORDER BY periode;

-- 03_per_genre

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT genre_name, SUM(line_total) AS nilai, SUM(quantity) AS unit
        FROM fact
        GROUP BY genre_name
        ORDER BY nilai DESC;

-- 04_per_negara

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT billing_country, SUM(line_total) AS nilai,
               COUNT(DISTINCT invoice_id) AS invoices
        FROM fact
        GROUP BY billing_country
        ORDER BY nilai DESC;

-- 05_lagu_terlaris

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT track_id, track_name, SUM(quantity) AS unit,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY track_id, track_name
        ORDER BY unit DESC, nilai DESC
        LIMIT 10;

-- 06_artis_teratas

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT artist_name, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY artist_name
        ORDER BY nilai DESC
        LIMIT 10;

-- 07_per_media

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT media_type, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY media_type
        ORDER BY nilai DESC;

-- 08_per_tahun

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT YEAR(invoice_date) AS tahun,
               SUM(line_total) AS nilai,
               COUNT(DISTINCT invoice_id) AS invoices
        FROM fact
        GROUP BY YEAR(invoice_date)
        ORDER BY tahun;

-- 09_pelanggan_teratas

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT customer_id, customer_name,
               COUNT(DISTINCT invoice_id) AS invoices,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY customer_id, customer_name
        ORDER BY nilai DESC
        LIMIT 10;

-- 10_album_teratas

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT album_title, artist_name, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY album_title, artist_name
        ORDER BY nilai DESC
        LIMIT 10;

-- 11_tabel_detail

WITH fact AS (
    SELECT
        i.InvoiceId AS invoice_id,
        i.InvoiceDate AS invoice_date,
        i.CustomerId AS customer_id,
        TRIM(CONCAT(COALESCE(c.FirstName, ''), ' ', COALESCE(c.LastName, ''))) AS customer_name,
        i.BillingCountry AS billing_country,
        il.InvoiceLineId AS invoice_line_id,
        il.TrackId AS track_id,
        t.Name AS track_name,
        COALESCE(g.Name, 'Tidak diketahui') AS genre_name,
        COALESCE(mt.Name, 'Tidak diketahui') AS media_type,
        COALESCE(al.Title, 'Tidak diketahui') AS album_title,
        COALESCE(ar.Name, 'Tidak diketahui') AS artist_name,
        il.Quantity AS quantity,
        il.UnitPrice AS unit_price,
        il.UnitPrice * il.Quantity AS line_total
    FROM invoice AS i
    JOIN invoiceline AS il ON il.InvoiceId = i.InvoiceId
    JOIN track AS t ON t.TrackId = il.TrackId
    JOIN customer AS c ON c.CustomerId = i.CustomerId
    LEFT JOIN genre AS g ON g.GenreId = t.GenreId
    LEFT JOIN mediatype AS mt ON mt.MediaTypeId = t.MediaTypeId
    LEFT JOIN album AS al ON al.AlbumId = t.AlbumId
    LEFT JOIN artist AS ar ON ar.ArtistId = al.ArtistId
    WHERE DATE(i.InvoiceDate) BETWEEN '1900-01-01' AND '2100-12-31'
      AND (NULL IS NULL OR i.BillingCountry = NULL)
      AND (NULL IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = NULL)
)

SELECT invoice_id, invoice_date, customer_name, billing_country,
               track_name, genre_name, artist_name, quantity,
               unit_price, line_total
        FROM fact
        ORDER BY invoice_date DESC, invoice_id DESC
        LIMIT 1000;
