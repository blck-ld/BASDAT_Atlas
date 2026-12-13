"""Koneksi MySQL dan berkas demo lokal yang dibuka dalam mode baca."""

from contextlib import closing
from pathlib import Path
import sqlite3
import pandas as pd
import streamlit as st
from sqlalchemy import URL, create_engine, text

ROOT = Path(__file__).resolve().parent
DEMO = "Demo"
MYSQL = "MySQL"


@st.cache_resource
def engine(database):
    cfg = st.secrets["mysql"]
    url = URL.create(
        "mysql+pymysql",
        username=cfg["user"],
        password=cfg["password"],
        host=cfg.get("host", "localhost"),
        port=int(cfg.get("port", 3306)),
        database=database,
    )
    return create_engine(url, pool_pre_ping=True, connect_args={"connect_timeout": 5})


@st.cache_data(ttl=600, show_spinner=False)
def query(source, database, sql, params=None):
    if database not in {"classicmodels", "chinook"}:
        raise ValueError("Dataset tidak tersedia.")
    if source == DEMO:
        uri = (ROOT / "demo" / (database + ".db")).as_uri() + "?mode=ro"
        with closing(sqlite3.connect(uri, uri=True)) as conn:
            conn.create_function("CONCAT", -1, lambda *args: "".join(map(str, args)))
            conn.create_function("YEAR", 1, lambda value: int(value[:4]))
            conn.create_function(
                "DATE_FORMAT", 2, lambda value, fmt: pd.Timestamp(value).strftime(fmt)
            )
            return pd.read_sql_query(sql, conn, params=params or {})
    with engine(database).connect() as conn:
        return pd.read_sql_query(text(sql), conn, params=params or {})
