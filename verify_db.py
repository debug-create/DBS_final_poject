import os
import pymysql
from dotenv import load_dotenv
import setup_db

def get_db_connection():
    project_dir = os.path.dirname(__file__)
    load_dotenv(dotenv_path=os.path.join(project_dir, ".env"))

    host = os.getenv("DB_HOST", "127.0.0.1")
    port = int(os.getenv("DB_PORT", "3306"))
    user = os.getenv("DB_USER", "root")
    password = os.getenv("DB_PASS", "")

    return pymysql.connect(
        host=host,
        port=port,
        user=user,
        password=password,
        database="moneypal_db",
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,
    )

def main():
    conn = get_db_connection()
    try:
        cur = conn.cursor()

        cur.execute("""
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'moneypal_db' AND table_type = 'BASE TABLE'
            ORDER BY table_name;
        """)
        tables = cur.fetchall()
        table_count = len(tables)

        cur.execute("SELECT COUNT(*) AS count FROM information_schema.views WHERE table_schema = 'moneypal_db';")
        views_count = cur.fetchone()['count']

        cur.execute("SELECT COUNT(*) AS count FROM information_schema.routines WHERE routine_schema = 'moneypal_db' AND routine_type = 'FUNCTION';")
        fn_count = cur.fetchone()['count']

        cur.execute("SELECT COUNT(*) AS count FROM information_schema.triggers WHERE trigger_schema = 'moneypal_db';")
        trigger_count = cur.fetchone()['count']

        cur.execute("SELECT COUNT(*) AS count FROM information_schema.events WHERE event_schema = 'moneypal_db';")
        event_count = cur.fetchone()['count']

        project_dir = os.path.dirname(__file__)
        with open(os.path.join(project_dir, "sql", "08_complex_queries.sql"), "r", encoding="utf8") as f:
            query_data = f.read()

        queries = list(setup_db._iter_sql_statement_strings(query_data))
        
        q_passed = True
        failed_queries = []
        
        print("--- Running Complex Queries ---")
        for i, q in enumerate(queries, 1):
            if "USE moneypal_db" in q.upper():
                continue
            try:
                cur.execute(q)
            except Exception as e:
                q_passed = False
                failed_queries.append((i, q, str(e)))
                print(f"Q{i} FAILED: {e}")

        print("\n--- Final Status Report ---")
        t_status = "✅" if table_count == 43 else "❌"
        v_status = "✅" if views_count == 10 else "❌"
        f_status = "✅" if fn_count == 6 else "❌"
        tr_status = "✅" if trigger_count == 8 else "❌"
        e_status = "✅" if event_count == 5 else "❌"
        q_status = "✅ ALL PASSED" if q_passed else "❌ FAILED"

        print(f"{t_status} Tables:    {table_count}/43")
        print(f"{v_status} Views:     {views_count}/10")
        print(f"{f_status} Functions: {fn_count}/6")
        print(f"{tr_status} Triggers:  {trigger_count}/8")
        print(f"{e_status} Events:    {event_count}/5")
        print(f"{'✅ Q1-Q12:    ALL PASSED' if q_passed else '❌ Q1-Q12:    SOME PRODUCED ERRORS'}")

        if not q_passed:
            print("\nErrors below:")
            for qid, qtext, qerr in failed_queries:
                print(f"Index {qid}: {qerr}")
                print(f"Query: {qtext[:200]}...\n")

    finally:
        conn.close()

if __name__ == '__main__':
    main()