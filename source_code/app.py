from base64 import b64encode
from html import escape
from pathlib import Path

import pandas as pd
import plotly.graph_objects as go
import streamlit as st

from datasource import DEMO, MYSQL, query
from queries import CHINOOK_QUERIES, QUERIES

ROOT = Path(__file__).resolve().parent
st.set_page_config(page_title="Atlas · BASDAT", page_icon="◩", layout="wide")
st.html((ROOT / "assets/style.css").read_text(encoding="utf-8"))
MONTHS = "Jan Feb Mar Apr Mei Jun Jul Agu Sep Okt Nov Des".split()
PALETTES = {
    "Classicmodels": ["#FFAC75", "#E0CA8B", "#ACCBB6", "#86ADBF", "#AA9EBB", "#BD8D89"],
    "Chinook": ["#8CD9BE", "#8CBFD2", "#BEACD3", "#E6B89F", "#D5C68F", "#8AADB1"],
}
EXTRA = {
    "Classicmodels": [
        "Pelanggan teratas",
        "Skala produk",
        "Penjualan tahunan",
        "Pesanan per negara",
        "Vendor teratas",
    ],
    "Chinook": [
        "Artis teratas",
        "Tipe media",
        "Pendapatan tahunan",
        "Pelanggan teratas",
        "Album teratas",
    ],
}

#Nama kelompok
DEVELOPERS = [
    ("Rizqi Zulfa Amalia", "25031030010"),
    ("Della Nurlaila", "25031030020"),
    ("Sofya Tyasa Amelia Putri", "25031030059"),
    ("Rayhan Malik Husein Al Fairuz", "25031030065"),
]

def number(value, digits=0):
    return f"{float(value):,.{digits}f}".translate(str.maketrans(".,", ",."))


def short_date(value):
    return f"{value.day} {MONTHS[value.month - 1]} {value.year}"


@st.cache_data(show_spinner=False)
def art(dataset):
    return b64encode(
        (ROOT / "assets" / (dataset.lower() + ".webp")).read_bytes()
    ).decode()


def sidebar():
    with st.sidebar:
        st.html(
            '<div class="brand"><span class="symbol"><i></i><i></i><i></i></span><span>Atlas<span class="brand-dot">.</span></span></div><div class="brand-sub">UNY · BASDAT ANALYTICS</div>'
        )
        st.markdown('<div class="rail-heading">Navigasi</div>', unsafe_allow_html=True)
        page = st.radio(
            "Navigasi",
            ["Overview", "Database 1", "Database 2", "Tentang"],
            key="nav_page",
            label_visibility="collapsed",
        )
        st.divider()
        try:
            configured = "mysql" in st.secrets
        except (FileNotFoundError, st.errors.StreamlitSecretNotFoundError):
            configured = False
        source = st.selectbox(
            "Sumber data",
            [DEMO, MYSQL],
            index=int(configured),
            format_func=lambda item: (
                "Data simulasi" if item == DEMO else "MySQL langsung"
            ),
        )
        if page in ("Database 1", "Database 2"):
            st.caption("Database aktif: " + ("Chinook" if page == "Database 1" else "Classicmodels"))
        if st.button("Muat ulang data", icon=":material/refresh:", type="tertiary"):
            query.clear()
    return page, source


def overview_page():
    st.html(
        '<div class="crumb"><span>BASDAT <b>/</b> <strong>Overview</strong></span><span class="status"><i></i>Dashboard utama</span></div>'
        '<div class="hero overview-hero"><div class="hero-inner"><div class="eyebrow"><i></i>DATABASE ANALYTICS DASHBOARD</div><h1>Database Analytics Dashboard<span>.</span></h1><p>Implementasi Dashboard Interaktif untuk Analisis Database Chinook dan Classicmodels.</p></div></div>'
    )

    with st.container(border=True):
        st.markdown("### :material/group: Identitas Pengembang")
        rows = "".join(
            f"| {i} | {name} | {nim} |\n"
            for i, (name, nim) in enumerate(DEVELOPERS, start=1)
        )
        st.markdown("| No. | Nama | NIM |\n|---|---|---|\n" + rows)

    st.markdown("### Pilih database")
    left, right = st.columns(2)
    with left.container(border=True):
        st.markdown("#### :material/database: Database 1 · Chinook")
        st.markdown("**Database musik digital**")
        st.write("Analisis transaksi pembelian musik, invoice, pelanggan, genre, artis, dan lagu.")
        st.caption("Fokus analisis: pendapatan item, tren invoice, kontribusi genre, dan pasar.")
        st.button(
            "Buka Dashboard 1 →",
            key="open_chinook",
            use_container_width=True,
            on_click=lambda: st.session_state.update(nav_page="Database 1"),
        )
    with right.container(border=True):
        st.markdown("#### :material/database: Database 2 · Classicmodels")
        st.markdown("**Database penjualan model koleksi**")
        st.write("Analisis pesanan produk, pelanggan, negara, kategori produk, dan vendor.")
        st.caption("Fokus analisis: nilai pesanan, tren penjualan, kontribusi kategori, dan produk terlaris.")
        st.button(
            "Buka Dashboard 2 →",
            key="open_classicmodels",
            use_container_width=True,
            on_click=lambda: st.session_state.update(nav_page="Database 2"),
        )
    with st.container(border=True):
        st.markdown("### :material/track_changes: Tujuan Proyek")
        st.write(
            "Membangun dashboard analitik untuk mengolah dan menyajikan informasi dari dua database relasional secara interaktif. "
            "Dashboard membantu pengguna memahami kinerja penjualan melalui indikator utama, tren waktu, komposisi kategori, "
            "perbandingan pasar, serta detail transaksi."
        )

        
def about_page():
    st.html(
        '<div class="crumb"><span>BASDAT <b>/</b> <strong>Tentang</strong></span><span class="status"><i></i>Informasi aplikasi</span></div>'
        '<div class="hero about-hero"><div class="hero-inner"><div class="eyebrow"><i></i>INFORMASI PROYEK</div><h1>Tentang Aplikasi<span>.</span></h1><p>Mengenal Database Analytics Dashboard dan teknologi yang digunakan.</p></div></div>'
    )
    with st.container(border=True):
        st.markdown("### :material/info: Tentang Aplikasi")
        st.write(
            "Database Analytics Dashboard adalah aplikasi dashboard berbasis Streamlit yang digunakan untuk "
            "menganalisis dan memvisualisasikan data dari dua database relasional, yaitu Chinook dan Classicmodels. "
            "Aplikasi menyajikan ringkasan kinerja, grafik interaktif, filter analisis, detail transaksi, dan eksplorasi query SQL."
        )
    left, right = st.columns(2)
    with left.container(border=True):
        st.markdown("### :material/settings: Informasi Proyek")
        st.markdown(
            "| Keterangan | Informasi |\n|---|---|\n"
            "| Nama aplikasi | BASDAT_Atlas |\n"
            "| Teknologi | Python dan Streamlit |\n"
            "| Visualisasi | Plotly |\n"
            "| Database | Chinook dan Classicmodels |\n"
            "| Sumber data | SQLite demo / MySQL |\n"
            "| Tujuan | Analisis dan visualisasi data interaktif |"
        )
    with right.container(border=True):
        st.markdown("### :material/description: Kontak / Pengembang")
        st.write("Dashboard ini dibuat untuk keperluan pembelajaran Basis Data dan Analitik Data.")
        st.write("Proyek menampilkan penerapan pengolahan data, query SQL, dan visualisasi informasi dari database relasional.")
        st.divider()
        st.markdown("*Terima kasih telah menggunakan aplikasi ini!*")


def filters(music, database, source):
    date_col, table = (
        ("DATE(InvoiceDate)", "invoice")
        if music
        else ("orderDate", "orders WHERE status = 'Shipped'")
    )
    meta = query(
        source,
        database,
        f"SELECT MIN({date_col}) AS awal, MAX({date_col}) AS akhir FROM {table}",
    ).iloc[0]
    if pd.isna(meta.awal):
        st.info("Belum ada transaksi pada dataset ini.")
        st.stop()
    country_sql = (
        "SELECT DISTINCT BillingCountry AS negara FROM invoice"
        if music
        else "SELECT DISTINCT country AS negara FROM customers"
    )
    cat_sql = (
        "SELECT DISTINCT COALESCE(g.Name, 'Tidak diketahui') AS kategori FROM track t LEFT JOIN genre g ON g.GenreId=t.GenreId"
        if music
        else "SELECT DISTINCT productLine AS kategori FROM products"
    )
    countries = (
        query(source, database, country_sql + " ORDER BY negara")
        .negara.dropna()
        .tolist()
    )
    categories = (
        query(source, database, cat_sql + " ORDER BY kategori")
        .kategori.dropna()
        .tolist()
    )
    lo, hi = pd.to_datetime(meta.awal).date(), pd.to_datetime(meta.akhir).date()
    prefix = f"{source}/{database}/"
    with st.sidebar:
        st.divider()
        st.html('<div class="rail-heading">Filter analisis</div>')

        def reset():
            for key in ["tanggal", "negara", "kategori"]:
                st.session_state.pop(prefix + key, None)

        dates = st.date_input(
            "Periode transaksi",
            value=(lo, hi),
            min_value=lo,
            max_value=hi,
            format="DD/MM/YYYY",
            key=prefix + "tanggal",
        )
        country = st.selectbox(
            "Negara penagihan" if music else "Negara pelanggan",
            [None] + countries,
            format_func=lambda v: v or "Semua negara",
            key=prefix + "negara",
        )
        category = st.selectbox(
            "Genre" if music else "Kategori produk",
            [None] + categories,
            format_func=lambda v: v or ("Semua genre" if music else "Semua kategori"),
            key=prefix + "kategori",
        )
        st.button(
            "Reset filter",
            type="tertiary",
            on_click=reset,
            icon=":material/restart_alt:",
        )
    if len(dates) != 2:
        st.info("Lengkapi tanggal akhir untuk melihat hasil analisis.")
        st.stop()
    return {
        "date_start": dates[0],
        "date_end": dates[1],
        "billing_country" if music else "country": country,
        "genre" if music else "product_line": category,
    }


def chart(fig, *, height=245, margin=None, **layout):
    fig.update_layout(
        template="none",
        height=height,
        margin=margin or dict(l=48, r=12, t=12, b=30),
        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",
        font=dict(family="Arial, sans-serif", size=12, color="#BBC2BD"),
        separators=",.",
        hoverlabel=dict(bgcolor="#262C29", font_color="#FFFFFF"),
        **layout,
    )
    st.plotly_chart(
        fig,
        theme=None,
        width="stretch",
        config={"displaylogo": False, "displayModeBar": False},
    )


def trend_panel(data, palette):
    st.markdown("### Tren penjualan")
    freq = st.radio(
        "Interval grafik",
        ["Bulanan", "Triwulanan"],
        horizontal=True,
        label_visibility="collapsed",
    )
    trend = data["02_trend_bulanan"].copy()
    trend.index = pd.PeriodIndex(trend.periode, freq="M")
    trend = trend.nilai.reindex(
        pd.period_range(trend.index.min(), trend.index.max(), freq="M"), fill_value=0
    )
    if freq == "Triwulanan":
        trend = trend.groupby(trend.index.asfreq("Q")).sum()
    labels = [
        f"{MONTHS[t.month - 1]} {t.year}"
        if freq == "Bulanan"
        else f"TW {t.quarter} · {t.year}"
        for t in trend.index
    ]
    fig = go.Figure(
        go.Scatter(
            x=labels,
            y=trend,
            mode="lines+markers",
            line=dict(color=palette[0], width=3),
            marker=dict(size=5),
            fill="tozeroy",
            fillcolor="rgba(162,161,129,.10)",
            hovertemplate="%{x}<br>Nilai penjualan  %{y:,.2f}<extra></extra>",
        )
    )
    step = max(1, (len(labels) + 4) // 5)
    fig.update_xaxes(
        type="category", tickvals=labels[::step], showgrid=False, fixedrange=True
    )
    fig.update_yaxes(
        gridcolor="#303532",
        zeroline=False,
        rangemode="tozero",
        nticks=5,
        fixedrange=True,
    )
    chart(fig, height=220, hovermode="x unified")


def mix_panel(frame, field, palette, music):
    st.markdown("### " + ("Kontribusi genre" if music else "Kontribusi kategori"))
    values = frame.set_index(field).nilai.copy()
    if len(values) > 5:
        values = pd.concat(
            [values.iloc[:5], pd.Series({"Kategori lainnya": values.iloc[5:].sum()})]
        )
    if values.sum() <= 0 or (values < 0).any():
        st.dataframe(frame, hide_index=True)
        return
    lead = float(values.iloc[0] / values.sum() * 100)
    pie = go.Figure(
        go.Pie(
            labels=values.index,
            values=values,
            sort=False,
            direction="clockwise",
            hole=0.78,
            textinfo="none",
            marker=dict(colors=palette, line=dict(color="#191C1B", width=3)),
            hovertemplate="%{label}<br>%{value:,.2f} · %{percent}<extra></extra>",
        )
    )
    chart(
        pie,
        height=204,
        margin=dict(l=2, r=2, t=6, b=6),
        showlegend=False,
        annotations=[
            dict(
                x=0.5,
                y=0.5,
                text=f"<b>{number(lead, 1)}%</b><br><span style='font-size:11px'>Terbesar</span>",
                showarrow=False,
                font=dict(size=22, color="#F1EFE6"),
            )
        ],
    )
    st.html(
        '<div class="legend">'
        + "".join(
            f'<span><i style="background:{color}"></i>{escape(str(name))}</span>'
            for color, name in zip(palette, values.index)
        )
        + "</div>"
    )


def bar_panel(frame, key, value, accent):
    listed = frame.head(10).iloc[::-1]
    names = listed[key].astype(str).tolist()
    fig = go.Figure(
        go.Bar(
            y=list(range(len(names))),
            x=listed[value],
            orientation="h",
            marker_color=accent,
            customdata=names,
            hovertemplate="%{customdata}<br>%{x:,.2f}<extra></extra>",
        )
    )
    fig.update_yaxes(
        tickmode="array",
        tickvals=list(range(len(names))),
        ticktext=[s if len(s) < 24 else s[:22] + "…" for s in names],
        fixedrange=True,
        automargin=True,
    )
    fig.update_xaxes(gridcolor="#303532", fixedrange=True, zeroline=False)
    chart(
        fig,
        height=max(188, 30 * len(names) + 35),
        margin=dict(l=8, r=20, t=5, b=26),
        bargap=0.45,
    )


def overview(data, music, palette, label):
    cat = data["03_per_genre" if music else "03_per_kategori"]
    geo = data["04_per_negara"]
    top = data["05_lagu_terlaris" if music else "05_produk_terlaris"]
    category, country, item = (
        ("genre_name", "billing_country", "track_name")
        if music
        else ("productLine", "country", "productName")
    )
    left, right = st.columns([1.55, 1])
    with left.container(border=True):
        trend_panel(data, palette)
    with right.container(border=True):
        mix_panel(cat, category, palette, music)
    st.markdown("### Sorotan periode")
    for box, (heading, name, n, unit) in zip(
        st.columns(3),
        [
            (
                "Genre teratas" if music else "Kategori teratas",
                cat.iloc[0][category],
                cat.iloc[0].nilai,
                label,
            ),
            ("Pasar teratas", geo.iloc[0][country], geo.iloc[0].nilai, label),
            (
                "Lagu terlaris" if music else "Produk terlaris",
                top.iloc[0][item],
                top.iloc[0].unit,
                "Unit terjual",
            ),
        ],
    ):
        box.html(
            f'<div class="insight"><small>{heading}</small><strong>{escape(str(name))}</strong><span>{unit} · {number(n, 0 if unit == "Unit terjual" else 2)}</span></div>'
        )
    a, b = st.columns(2)
    with a.container(border=True):
        st.markdown("### Pasar dengan penjualan tertinggi")
        bar_panel(geo, country, "nilai", palette[2])
    with b.container(border=True):
        st.markdown("### " + ("Lagu" if music else "Produk") + " terlaris")
        bar_panel(top, item, "unit", palette[0])


def transactions(data, database):
    st.markdown("### Detail transaksi")
    frame = data["11_tabel_detail"]
    term = st.text_input(
        "Cari pada tabel",
        placeholder="Nama, negara, atau nomor transaksi…",
        key="search" + database,
    )
    if term.strip():
        frame = frame[
            frame.astype(str)
            .apply(lambda col: col.str.contains(term.strip(), case=False, regex=False))
            .any(axis=1)
        ]
    st.caption(
        f"{number(len(frame))} baris ditampilkan dari maksimal 1.000 baris terbaru pada filter aktif."
    )
    st.dataframe(frame, hide_index=True, width="stretch")
    st.download_button(
        "Unduh CSV",
        frame.to_csv(index=False).encode("utf-8-sig"),
        file_name=f"{database}_transaksi.csv",
        mime="text/csv",
        icon=":material/download:",
    )


def main():
    page, source = sidebar()
    if page == "Overview":
        overview_page()
        return
    if page == "Tentang":
        about_page()
        return
    dataset = "Chinook" if page == "Database 1" else "Classicmodels"
    music = dataset == "Chinook"
    database = dataset.lower()
    palette = PALETTES[dataset]
    mode = "Data simulasi" if source == DEMO else "MySQL"
    st.html(
        f'<div class="crumb"><span>BASDAT <b>/</b> Workspace <b>/</b> <strong>{dataset}</strong></span><span class="status"><i></i>{mode}</span></div>'
    )
    title = "Penjualan musik digital" if music else "Penjualan model koleksi"
    sub = (
        "Telusuri pembelian lagu, kontribusi genre, dan pasar musik."
        if music
        else "Telusuri nilai pesanan, koleksi terlaris, dan kontribusi pasar."
    )
    st.html(
        f'<div class="hero" style="--accent:{palette[0]};background-image:linear-gradient(90deg,rgba(16,18,17,.98) 0%,rgba(16,18,17,.82) 32%,rgba(16,18,17,0) 75%),url(data:image/webp;base64,{art(dataset)})"><div class="hero-inner"><div class="eyebrow"><i></i>{title}</div><h1>{dataset}<span>.</span></h1><p>{sub}</p></div></div>'
    )
    queries = CHINOOK_QUERIES if music else QUERIES
    try:
        params = filters(music, database, source)
        with st.spinner("Membaca transaksi…"):
            data = {
                key: query(source, database, sql, params)
                for key, sql in queries.items()
            }
    except Exception as exc:
        if source == DEMO:
            raise
        st.error(
            "MySQL belum dapat dibaca. Cek layanan XAMPP, konfigurasi secrets.toml, nama tabel, dan izin SELECT. Pilih Data simulasi di sidebar untuk membuka demo."
        )
        st.caption("Jenis kesalahan: " + type(exc).__name__)
        return
    kpi = data["01_kpi"].iloc[0]
    rows = kpi["invoices" if music else "orders"]
    if not rows:
        st.info(
            "Tidak ada transaksi untuk kombinasi filter ini. Gunakan Reset filter atau pilih periode lain."
        )
        return
    label = "Pendapatan item" if music else "Nilai pesanan"
    st.html(
        f'<div class="section"><h2>Ringkasan kinerja</h2><span>{short_date(params["date_start"])} — {short_date(params["date_end"])}</span></div>'
    )
    metrics = [
        (
            label,
            kpi["revenue" if music else "total_value"],
            2,
            "Harga × kuantitas" if music else "Pesanan berstatus Shipped",
            "∑",
        ),
        ("Invoice" if music else "Pesanan", rows, 0, "Transaksi unik", "≡"),
        ("Pelanggan aktif", kpi.customers, 0, "Pelanggan unik", "◎"),
        ("Unit terjual", kpi.units, 0, "Total kuantitas", "▦"),
    ]
    for col, (name, value, precision, detail, icon), color in zip(
        st.columns(4), metrics, palette[:4]
    ):
        col.html(
            f'<div class="metric"><div class="metric-label"><span class="metric-icon" style="color:{color}">{icon}</span>{name}</div><strong>{number(value, precision)}</strong><small>{detail}</small></div>'
        )
    summary, detail, lab = st.tabs(["Ringkasan", "Transaksi", "Laboratorium SQL"])
    with summary:
        overview(data, music, palette, label)
    with detail:
        transactions(data, database)
    with lab:
        st.markdown("### Laboratorium SQL")
        labels = [
            "Indikator kinerja",
            "Tren bulanan",
            "Kontribusi genre" if music else "Kontribusi kategori",
            "Kontribusi negara",
            "Lagu terlaris" if music else "Produk terlaris",
            *EXTRA[dataset],
            "Detail transaksi",
        ]
        names = list(queries)
        choice = st.selectbox(
            "Pilih query analitik",
            names,
            format_func=lambda k: f"{k[:2]} · {labels[names.index(k)]}",
            key="sql" + database,
        )
        st.caption(
            "Hasil query mengikuti filter aktif. Nilai transaksi dihitung per baris item sebelum diagregasi."
        )
        st.dataframe(data[choice], hide_index=True, width="stretch")
        with st.expander("Lihat SQL dan parameter"):
            st.code(queries[choice].strip(), language="sql")
            st.json(
                {
                    key: str(value) if value is not None else None
                    for key, value in params.items()
                }
            )
    st.html(
        f'<div class="footer"><span>Atlas · Basis Data Statistika</span><span>{dataset} / {mode}</span></div>'
    )


main()
