"""
Run MoneyPal MySQL schema setup from Python.
Executes the numbered SQL files from the /sql directory in order.
"""
from __future__ import annotations

import os
from dataclasses import dataclass
from typing import Iterable

import pymysql
from dotenv import load_dotenv


@dataclass(frozen=True)
class DBConfig:
    host: str
    port: int
    user: str
    password: str


def _iter_sql_statement_strings(sql_text: str) -> Iterable[str]:
    """
    Convert a MySQL script (with DELIMITER changes) into executable statement strings.
    """
    delimiter = ";"
    buf_lines: list[str] = []

    def flush() -> str | None:
        nonlocal buf_lines
        stmt = "".join(buf_lines).strip()
        buf_lines = []
        if not stmt:
            return None
        return stmt

    for raw_line in sql_text.splitlines(keepends=True):
        line = raw_line.rstrip("\r\n")
        stripped = line.strip()

        if stripped.upper().startswith("DELIMITER "):
            parts = stripped.split(None, 1)
            if len(parts) == 2:
                delimiter = parts[1].strip()
            continue

        buf_lines.append(raw_line)
        candidate = "".join(buf_lines).rstrip()
        if delimiter and candidate.endswith(delimiter):
            stmt = candidate[: -len(delimiter)].strip()
            buf_lines = []
            if stmt:
                yield stmt

    last = flush()
    if last:
        yield last


def run_sql_file(conn: pymysql.Connection, path: str) -> None:
    with open(path, "r", encoding="utf-8") as f:
        sql_text = f.read()

    statements = list(_iter_sql_statement_strings(sql_text))
    if not statements:
        print(f"[skip] {os.path.basename(path)} (no statements parsed)")
        return

    print(f"[run] {os.path.basename(path)} ({len(statements)} statements)")
    with conn.cursor() as cur:
        for i, stmt in enumerate(statements, start=1):
            try:
                cur.execute(stmt)
            except Exception as e:
                prefix = stmt[:300].replace("\n", " ")
                raise RuntimeError(
                    f"Failed executing statement {i}/{len(statements)} in {os.path.basename(path)}.\n"
                    f"Statement starts with: {prefix}\n"
                    f"Original error: {e}"
                ) from e


def main() -> None:
    project_dir = os.path.dirname(__file__)
    load_dotenv(dotenv_path=os.path.join(project_dir, ".env"))

    cfg = DBConfig(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "3306")),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASS", ""),
    )

    order = [
        "01_schema.sql",
        "02_seed_data.sql",
        "03_views.sql",
        "04_functions.sql",
        "05_procedures.sql",
        "06_triggers.sql",
        "07_events.sql",
    ]
    paths = [os.path.join(project_dir, "sql", s) for s in order]

    missing = [p for p in paths if not os.path.exists(p)]
    if missing:
        raise FileNotFoundError(f"Missing SQL files: {missing}")

    conn = pymysql.connect(
        host=cfg.host,
        port=cfg.port,
        user=cfg.user,
        password=cfg.password,
        charset="utf8mb4",
        cursorclass=pymysql.cursors.Cursor,
        autocommit=True,
    )

    try:
        for p in paths:
            run_sql_file(conn, p)
        print("\n✅ MoneyPal database setup complete.")
    finally:
        conn.close()


if __name__ == "__main__":
    main()