# Atlas · Dashboard Basis Data Statistika

Atlas menampilkan penjualan model koleksi dari Classicmodels dan penjualan musik dari Chinook. Setiap workspace memiliki empat KPI, grafik interaktif, sorotan periode, detail transaksi, dan 11 query analitik.

## Jalankan di laptop

Gunakan Python 3.10 atau lebih baru. Ekstrak seluruh ZIP, buka terminal pada folder yang berisi `app.py`, lalu jalankan dua perintah berikut.

**Windows**

```powershell
py -m pip install -r requirements.txt
py -m streamlit run app.py
```

**macOS atau Linux** dengan virtual environment

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m streamlit run app.py
```

Buka alamat lokal yang tercetak di terminal, biasanya http://localhost:8501. Instalasi paket pertama membutuhkan internet. Setelah itu, data dan ilustrasi demo tersedia lokal.

## Presentasi dengan data simulasi

Tanpa konfigurasi MySQL, Atlas otomatis membuka **Data simulasi**. Dua file di folder `demo/` memuat transaksi fiktif periode 2024–2025. Mode ini menjalankan query analitik proyek pada SQLite lokal dengan fungsi tanggal yang kompatibel.

1. Buka **Classicmodels**. Pada **Ringkasan**, arahkan kursor ke titik grafik untuk melihat nilai bulanan, lalu pilih **Triwulanan** untuk melihat agregasinya.
2. Pilih sebuah negara dan kategori di sidebar. Tunjukkan bagaimana KPI, komposisi, dan peringkat mengikuti pilihan tersebut. Tombol **Reset filter** mengembalikan seluruh periode.
3. Buka **Laboratorium SQL**, pilih **01 · Indikator kinerja**, lalu buka **Lihat SQL dan parameter** untuk menjelaskan asal angka tersebut.
4. Di **Transaksi**, cari nama pelanggan atau produk dan pilih **Unduh CSV**. File berisi baris yang cocok dengan pencarian di antara maksimal 1.000 baris terbaru yang ditampilkan.
5. Pilih **Chinook** untuk menelusuri genre, artis, dan album.

## Pakai MySQL atau XAMPP

Aktifkan MySQL 8+ atau MariaDB yang mendukung CTE. Siapkan database `classicmodels` dan `chinook` dengan tabel yang sesuai dengan query di folder `sql/`. Server Linux dengan nama tabel peka huruf besar-kecil harus memakai ejaan tabel seperti pada query aplikasi.

Salin `.streamlit/secrets.toml.example` menjadi `.streamlit/secrets.toml` dan isi host, port, nama pengguna, serta kata sandi. Jika menggunakan proyek lama, salin konfigurasi lokal milikmu ke folder baru. Akun untuk dashboard cukup memiliki izin SELECT pada kedua database.

Jalankan ulang aplikasi. Jika konfigurasi tersedia, **Sumber data** otomatis memakai **MySQL langsung**. Sidebar juga memungkinkan pergantian sumber secara manual. Opsi **Muat ulang data** membaca ulang hasil yang disimpan dalam cache. Untuk deployment, alamat host harus dapat dijangkau dari server yang menjalankan Streamlit.

## Definisi angka

- **Classicmodels** memakai tanggal pesanan dan status `Shipped`. Nilai pesanan adalah jumlah `quantityOrdered × priceEach` dari baris detail terpilih. Pembayaran tidak ikut dijumlahkan.
- **Chinook** memakai tanggal invoice dan negara penagihan. Pendapatan item adalah jumlah `Quantity × UnitPrice` pada baris invoice yang sesuai dengan filter.
- Jumlah pesanan, invoice, dan pelanggan dihitung secara unik. Nilai moneter mengikuti satuan pada database sumber.
- KPI dan grafik memakai semua baris yang memenuhi filter. Batas 1.000 baris hanya berlaku pada tabel detail dan unduhannya. Grafik komposisi menggabungkan kategori keenam dan seterusnya bila ada lebih dari lima kelompok.
