"""Analisis MySQL untuk Classicmodels dan Chinook."""

# Fact grain: satu baris per produk dalam satu pesanan.
# Tidak JOIN payments untuk mencegah penggandaan nilai pesanan.
# Hanya pesanan Shipped, dan tanggal berdasarkan orderDate.
FACT_CTE = """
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
      AND o.orderDate BETWEEN :date_start AND :date_end
      AND (:country IS NULL OR c.country = :country)
      AND (:product_line IS NULL OR p.productLine = :product_line)
)
"""

# Ada 11 query analisis berbeda yang benar-benar dijalankan untuk dashboard ini.
QUERIES = {
    "01_kpi": FACT_CTE
    + """
        SELECT COALESCE(SUM(line_total), 0) AS total_value,
               COUNT(DISTINCT orderNumber) AS orders,
               COUNT(DISTINCT customerNumber) AS customers,
               COALESCE(SUM(quantityOrdered), 0) AS units
        FROM fact
    """,
    "02_trend_bulanan": FACT_CTE
    + """
        SELECT DATE_FORMAT(orderDate, '%Y-%m') AS periode,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY DATE_FORMAT(orderDate, '%Y-%m')
        ORDER BY periode
    """,
    "03_per_kategori": FACT_CTE
    + """
        SELECT productLine, SUM(line_total) AS nilai,
               SUM(quantityOrdered) AS unit
        FROM fact
        GROUP BY productLine
        ORDER BY nilai DESC
    """,
    "04_per_negara": FACT_CTE
    + """
        SELECT country, SUM(line_total) AS nilai,
               COUNT(DISTINCT orderNumber) AS orders
        FROM fact
        GROUP BY country
        ORDER BY nilai DESC
    """,
    "05_produk_terlaris": FACT_CTE
    + """
        SELECT productName, SUM(quantityOrdered) AS unit,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY productCode, productName
        ORDER BY unit DESC, nilai DESC
        LIMIT 10
    """,
    "06_pelanggan_teratas": FACT_CTE
    + """
        SELECT customerNumber, customerName,
               COUNT(DISTINCT orderNumber) AS orders,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY customerNumber, customerName
        ORDER BY nilai DESC
        LIMIT 10
    """,
    "07_per_skala": FACT_CTE
    + """
        SELECT productScale, SUM(line_total) AS nilai,
               SUM(quantityOrdered) AS unit
        FROM fact
        GROUP BY productScale
        ORDER BY nilai DESC
    """,
    "08_per_tahun": FACT_CTE
    + """
        SELECT YEAR(orderDate) AS tahun,
               SUM(line_total) AS nilai,
               COUNT(DISTINCT orderNumber) AS orders
        FROM fact
        GROUP BY YEAR(orderDate)
        ORDER BY tahun
    """,
    "09_pesanan_per_negara": FACT_CTE
    + """
        SELECT country, COUNT(DISTINCT orderNumber) AS jumlah_pesanan
        FROM fact
        GROUP BY country
        HAVING COUNT(DISTINCT orderNumber) >= 1
        ORDER BY jumlah_pesanan DESC, country
        LIMIT 10
    """,
    "10_vendor_teratas": FACT_CTE
    + """
        SELECT productVendor, SUM(line_total) AS nilai
        FROM fact
        GROUP BY productVendor
        ORDER BY nilai DESC
        LIMIT 10
    """,
    "11_tabel_detail": FACT_CTE
    + """
        SELECT orderNumber, orderDate, customerName, country,
               productName, productLine, quantityOrdered,
               priceEach, line_total
        FROM fact
        ORDER BY orderDate DESC, orderNumber DESC
        LIMIT 1000
    """,
}


# CHINOOK: satu baris fakta = satu detail item invoice (invoiceline).
# Pendapatan berdasarkan harga aktual pada item, bukan JOIN invoice.Total
# yang bisa menduplikasi nilai jika invoice mengandung banyak item.
CHINOOK_FACT_CTE = """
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
    WHERE DATE(i.InvoiceDate) BETWEEN :date_start AND :date_end
      AND (:billing_country IS NULL OR i.BillingCountry = :billing_country)
      AND (:genre IS NULL OR COALESCE(g.Name, 'Tidak diketahui') = :genre)
)
"""

CHINOOK_QUERIES = {
    "01_kpi": CHINOOK_FACT_CTE
    + """
        SELECT COALESCE(SUM(line_total), 0) AS revenue,
               COUNT(DISTINCT invoice_id) AS invoices,
               COUNT(DISTINCT customer_id) AS customers,
               COALESCE(SUM(quantity), 0) AS units
        FROM fact
    """,
    "02_trend_bulanan": CHINOOK_FACT_CTE
    + """
        SELECT DATE_FORMAT(invoice_date, '%Y-%m') AS periode,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
        ORDER BY periode
    """,
    "03_per_genre": CHINOOK_FACT_CTE
    + """
        SELECT genre_name, SUM(line_total) AS nilai, SUM(quantity) AS unit
        FROM fact
        GROUP BY genre_name
        ORDER BY nilai DESC
    """,
    "04_per_negara": CHINOOK_FACT_CTE
    + """
        SELECT billing_country, SUM(line_total) AS nilai,
               COUNT(DISTINCT invoice_id) AS invoices
        FROM fact
        GROUP BY billing_country
        ORDER BY nilai DESC
    """,
    "05_lagu_terlaris": CHINOOK_FACT_CTE
    + """
        SELECT track_id, track_name, SUM(quantity) AS unit,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY track_id, track_name
        ORDER BY unit DESC, nilai DESC
        LIMIT 10
    """,
    "06_artis_teratas": CHINOOK_FACT_CTE
    + """
        SELECT artist_name, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY artist_name
        ORDER BY nilai DESC
        LIMIT 10
    """,
    "07_per_media": CHINOOK_FACT_CTE
    + """
        SELECT media_type, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY media_type
        ORDER BY nilai DESC
    """,
    "08_per_tahun": CHINOOK_FACT_CTE
    + """
        SELECT YEAR(invoice_date) AS tahun,
               SUM(line_total) AS nilai,
               COUNT(DISTINCT invoice_id) AS invoices
        FROM fact
        GROUP BY YEAR(invoice_date)
        ORDER BY tahun
    """,
    "09_pelanggan_teratas": CHINOOK_FACT_CTE
    + """
        SELECT customer_id, customer_name,
               COUNT(DISTINCT invoice_id) AS invoices,
               SUM(line_total) AS nilai
        FROM fact
        GROUP BY customer_id, customer_name
        ORDER BY nilai DESC
        LIMIT 10
    """,
    "10_album_teratas": CHINOOK_FACT_CTE
    + """
        SELECT album_title, artist_name, SUM(line_total) AS nilai,
               SUM(quantity) AS unit
        FROM fact
        GROUP BY album_title, artist_name
        ORDER BY nilai DESC
        LIMIT 10
    """,
    "11_tabel_detail": CHINOOK_FACT_CTE
    + """
        SELECT invoice_id, invoice_date, customer_name, billing_country,
               track_name, genre_name, artist_name, quantity,
               unit_price, line_total
        FROM fact
        ORDER BY invoice_date DESC, invoice_id DESC
        LIMIT 1000
    """,
}
