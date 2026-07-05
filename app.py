"""MoneyPal – Premium Finance Dashboard"""
from __future__ import annotations
import os
from datetime import datetime
from typing import Any
import pandas as pd
import pymysql
import streamlit as st
from dotenv import load_dotenv

load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), ".env"))
st.set_page_config(page_title="MoneyPal", page_icon="💎",
                   layout="wide", initial_sidebar_state="expanded")

if "theme"     not in st.session_state: st.session_state.theme     = "dark"
if "user_id"   not in st.session_state: st.session_state.user_id   = None
if "full_name" not in st.session_state: st.session_state.full_name = None
if "nav"       not in st.session_state: st.session_state.nav       = "Dashboard"

IS_DARK = st.session_state.theme == "dark"
_BG  = "#09090f" if IS_DARK else "#fafafa"
_SB  = "#0d0d14" if IS_DARK else "#f4f4f8"
_SUR = "#111118" if IS_DARK else "#ffffff"
_SU2 = "#16161f" if IS_DARK else "#f8f8fc"
_BDR = "#1f1f2e" if IS_DARK else "#e8e8f0"
_BD2 = "#2a2a3c" if IS_DARK else "#d0d0e0"
_TXT = "#e8e8f5" if IS_DARK else "#111128"
_MUT = "#6b6b8a" if IS_DARK else "#8888aa"
_ACC = "#818cf8" if IS_DARK else "#6366f1"
_AC2 = "#6366f1" if IS_DARK else "#4f52e0"
_OK  = "#4ade80" if IS_DARK else "#16a34a"
_ERR = "#f87171" if IS_DARK else "#dc2626"
_WRN = "#fbbf24" if IS_DARK else "#d97706"
_BRR = "#2d1b1b" if IS_DARK else "#fef2f2"
_BRG = "#1a2d1a" if IS_DARK else "#f0fdf4"
_SHD = "rgba(0,0,0,0.5)" if IS_DARK else "rgba(0,0,0,0.08)"
_ACT = "#1e1e2e" if IS_DARK else "#ebebf8"
_HOV = "rgba(255,255,255,0.04)" if IS_DARK else "rgba(0,0,0,0.04)"

_CSS_VARS = f"""
--bg:{_BG};--sb:{_SB};--sur:{_SUR};--sur2:{_SU2};
--bdr:{_BDR};--bdr2:{_BD2};--txt:{_TXT};--mut:{_MUT};
--acc:{_ACC};--acc2:{_AC2};--ok:{_OK};--err:{_ERR};
--wrn:{_WRN};--brr:{_BRR};--brg:{_BRG};--shd:{_SHD};
--r:12px;--r2:8px;--trans:all 0.25s cubic-bezier(0.4,0,0.2,1);
"""

st.markdown(f"""<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
:root{{{_CSS_VARS}}}

@keyframes fadeSlideUp{{from{{opacity:0;transform:translateY(12px);}}to{{opacity:1;transform:translateY(0);}}}}
.mp-kpi{{animation:fadeSlideUp 0.4s cubic-bezier(0.4,0,0.2,1) both;}}
.mp-kpi:nth-child(1){{animation-delay:0ms;}}
.mp-kpi:nth-child(2){{animation-delay:80ms;}}
.mp-kpi:nth-child(3){{animation-delay:160ms;}}
.mp-kpi:nth-child(4){{animation-delay:240ms;}}
.mp-kpi:nth-child(5){{animation-delay:320ms;}}
.mp-row{{animation:fadeSlideUp 0.3s cubic-bezier(0.4,0,0.2,1) both;}}
</style>""", unsafe_allow_html=True)

@st.cache_resource
def get_conn():
    return pymysql.connect(
        host=os.getenv("DB_HOST","localhost"), port=int(os.getenv("DB_PORT",3306)),
        db=os.getenv("DB_NAME","moneypal_db"), user=os.getenv("DB_USER","root"),
        password=os.getenv("DB_PASS",""), charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor, autocommit=True)

def qdf(sql, params=()):
    try:
        conn = get_conn()
        with conn.cursor() as cur: cur.execute(sql, params); rows = cur.fetchall()
        if rows:
            df = pd.DataFrame(rows); df.columns=[c.lower() for c in df.columns]; return df
        return pd.DataFrame()
    except Exception as e:
        if "Access denied" not in str(e): st.error(f"DB error: {e}")
        return pd.DataFrame()

def qone(sql, params=()):
    try:
        conn = get_conn()
        with conn.cursor() as cur: cur.execute(sql, params); r = cur.fetchone()
        return list(r.values())[0] if r else None
    except: return None

def exec_sql(sql, params=()):
    try:
        with get_conn().cursor() as cur: cur.execute(sql, params)
        return True
    except Exception as e: st.error(str(e)); return False

def call_proc(name, args=()):
    try:
        with get_conn().cursor() as cur: cur.callproc(name, args); return cur.fetchall()
    except Exception as e: st.error(str(e)); return []

def _greet():
    h = datetime.now().hour
    return "Good morning" if h<12 else "Good afternoon" if h<17 else "Good evening"

def sec_label(text):
    st.markdown(
        "<div style='font-size:11px;font-weight:500;letter-spacing:0.08em;"
        "text-transform:uppercase;color:var(--mut);padding:24px 0 10px;'>"
        + str(text) + "</div>", unsafe_allow_html=True)

def badge(txt, kind="neu"):
    styles = {
        "cr":  "background:var(--brg);color:var(--ok)",
        "db":  "background:var(--brr);color:var(--err)",
        "ok":  "background:rgba(74,222,128,0.1);color:var(--ok)",
        "err": "background:rgba(248,113,113,0.1);color:var(--err)",
        "wrn": "background:rgba(251,191,36,0.1);color:var(--wrn)",
        "neu": "background:rgba(107,107,138,0.15);color:var(--mut)",
        "acc": "background:rgba(129,140,248,0.12);color:var(--acc)",
    }
    s = styles.get(kind, styles["neu"])
    return ("<span style='" + s + ";padding:3px 8px;border-radius:5px;"
            "font-size:11px;font-weight:600;letter-spacing:0.04em;'>"
            + str(txt) + "</span>")

def fmt_inr(val, is_debit=False):
    try:
        n = float(str(val).replace(",","").replace("+",""))
        if is_debit or n < 0:
            return "<span style='color:var(--err);font-variant-numeric:tabular-nums;font-weight:600;'>-&#8377;" + f"{abs(n):,.0f}" + "</span>"
        return "<span style='color:var(--ok);font-variant-numeric:tabular-nums;font-weight:600;'>+&#8377;" + f"{abs(n):,.0f}" + "</span>"
    except: return str(val)

def kpi(label, value, dot_color="var(--acc)", hint=""):
    hint_h = "<div style='font-size:12px;color:var(--mut);margin-top:2px;'>" + str(hint) + "</div>" if hint else ""
    return (
        "<div class='mp-kpi' style='position:relative;background:var(--sur);border:1px solid var(--bdr);"
        "border-radius:var(--r);padding:22px 20px;display:flex;flex-direction:column;"
        "justify-content:space-between;min-height:130px;'>"
        + "<div style='position:absolute;top:14px;right:14px;width:7px;height:7px;border-radius:50%;background:"
        + dot_color + ";'></div>"
        + "<div style='font-size:11px;font-weight:500;letter-spacing:0.08em;text-transform:uppercase;color:var(--mut);'>"
        + str(label) + "</div>"
        + "<div><div style='font-size:30px;font-weight:700;letter-spacing:-0.03em;color:var(--txt);line-height:1.1;'>"
        + str(value) + "</div>" + hint_h + "</div></div>"
    )

def kpi_row(cards):
    n = len(cards)
    st.markdown(
        "<div style='display:grid;grid-template-columns:repeat(" + str(n) + ",1fr);gap:14px;margin-bottom:4px;'>"
        + "".join(cards) + "</div>", unsafe_allow_html=True)

def prog_bar(pct, color="var(--acc)"):
    pct = min(max(float(pct or 0), 0), 100)
    clr = "var(--err)" if pct >= 100 else color
    return ("<div style='background:var(--bdr2);border-radius:99px;height:4px;overflow:hidden;margin-top:8px;'>"
            "<div style='height:100%;border-radius:99px;background:" + clr + ";width:" + str(pct) + "%;'></div></div>")

def html_table(df, cfg=None):
    cfg = cfg or {}
    if df is None or df.empty:
        st.markdown(
            "<div style='text-align:center;padding:48px;color:var(--mut);'>"
            "<div style='font-size:32px;margin-bottom:10px;'>&#9633;</div>"
            "<div style='font-size:13px;'>No records found.</div></div>",
            unsafe_allow_html=True)
        return
    ths = ""
    for c in df.columns:
        w = cfg.get(c, {}).get("w", "auto")
        ths += ("<th style='font-size:11px;font-weight:500;letter-spacing:0.08em;text-transform:uppercase;"
                "color:var(--mut);padding:12px 16px;border-bottom:1px solid var(--bdr);text-align:left;"
                "width:" + w + ";white-space:nowrap;'>" + c.replace("_"," ") + "</th>")
    rows_h = ""
    for i, (_, row) in enumerate(df.iterrows()):
        tds = ""
        for c in df.columns:
            val = row[c]; cc = cfg.get(c, {})
            if pd.isna(val): cell = "<span style='color:var(--mut);'>&mdash;</span>"
            elif cc.get("badge") == "txn":
                v = str(val); cell = badge(v, "db" if v=="debit" else "cr")
            elif cc.get("badge") == "status":
                v = str(val)
                bk = "ok" if v in ("paid","active","cleared","done") else "err" if v in ("due","overdue") else "neu"
                cell = badge(v, bk)
            elif cc.get("badge"):
                cell = badge(str(val))
            elif cc.get("inr"):
                is_db = str(row.get("txn_type","")) == "debit" or cc.get("force_neg")
                cell = fmt_inr(val, is_db)
            elif cc.get("pct"):
                cell = "<span style='color:var(--txt);font-variant-numeric:tabular-nums;'>" + str(val or 0) + "%</span>"
            else:
                cell = "<span style='color:var(--txt);'>" + str(val) + "</span>"
            align = cc.get("align", "left")
            tds += ("<td style='padding:13px 16px;border-bottom:1px solid var(--bdr2);"
                    "text-align:" + align + ";font-size:13px;'>" + cell + "</td>")
        rows_h += ("<tr class='mp-row' style='animation-delay:" + str(i*25) + "ms;background:var(--sur);"
                   "cursor:default;'>" + tds + "</tr>")
    st.markdown(
        "<div style='overflow-x:auto;border-radius:var(--r);border:1px solid var(--bdr);background:var(--sur);'>"
        "<table style='width:100%;border-collapse:collapse;'>"
        "<thead><tr>" + ths + "</tr></thead><tbody>" + rows_h + "</tbody></table></div>",
        unsafe_allow_html=True)

NAV_PAGES = ["Dashboard","Transactions","Budgets","Goals","Bills",
             "Loans & EMI","Investments","Insurance","Reports","DB Info"]
NAV_ICONS = {"Dashboard":"◈ ","Transactions":"⇄ ","Budgets":"◉ ","Goals":"◎ ",
             "Bills":"⊟ ","Loans & EMI":"◐ ","Investments":"▲ ",
             "Insurance":"⊕ ","Reports":"≋ ","DB Info":"⊞ "}

def render_sidebar(full_name):
    initials = "".join(w[0] for w in full_name.split()[:2]).upper()
    with st.sidebar:
        st.markdown(
            "<div style='padding:20px 6px 16px;'>"
            "<div style='font-size:22px;font-weight:700;letter-spacing:-0.02em;color:var(--txt);'>"
            "Money<span style='color:var(--acc);'>Pal</span></div></div>",
            unsafe_allow_html=True)
        nav_labels = [NAV_ICONS[p] + p for p in NAV_PAGES]
        cur_idx = NAV_PAGES.index(st.session_state.nav)
        chosen_lbl = st.radio("Navigation", nav_labels, index=cur_idx, label_visibility="collapsed")
        chosen = chosen_lbl.split(" ", 1)[1] if " " in chosen_lbl else chosen_lbl
        
        st.markdown("---")
        st.markdown(f"**Logged in as:**<br>{full_name}", unsafe_allow_html=True)
        
        if st.button("Sign out", use_container_width=True, key="signout"):
            st.session_state.user_id = None
            st.session_state.full_name = None
            st.rerun()
    if chosen != st.session_state.nav:
        st.session_state.nav = chosen
        st.rerun()
    return st.session_state.nav

def login_screen():
    _, col, _ = st.columns([1, 1, 1])
    with col:
        st.markdown(
            "<div style='margin-top:80px;text-align:center;'>"
            "<div style='font-size:28px;font-weight:700;letter-spacing:-0.02em;color:var(--txt);margin-bottom:6px;'>"
            "Money<span style='color:var(--acc);'>Pal</span></div>"
            "<div style='font-size:14px;color:var(--mut);margin-bottom:32px;'>Finance, clearly organised.</div>"
            "</div>",
            unsafe_allow_html=True)
        with st.form("login_form"):
            st.markdown("**Sign in to MoneyPal**")
            email = st.text_input("Email", value="demo@moneypal.edu", placeholder="Email address")
            password = st.text_input("Password", value="demo123", type="password", placeholder="Password")
            submitted = st.form_submit_button("Continue", use_container_width=True)
    if submitted:
        row = qdf(
            "SELECT user_id,full_name FROM app_users "
            "WHERE LOWER(email)=LOWER(%s) AND password_hash=SHA2(%s,256) AND is_active=1",
            (email.strip(), password))
        if not row.empty:
            st.session_state.user_id   = int(row.iloc[0]["user_id"])
            st.session_state.full_name = row.iloc[0]["full_name"]
            st.rerun()
        else:
            st.error("Invalid credentials — try demo@moneypal.edu / demo123")

def page_header(title, sub=""):
    st.markdown(f"## {title}")
    if sub:
        st.markdown(f"*{sub}*")
    st.markdown("---")

def dashboard(uid):
    name = st.session_state.full_name.split()[0]
    page_header("Dashboard", datetime.now().strftime("%A, %d %b %Y"))
    row = qdf("SELECT * FROM v_dashboard_summary WHERE user_id=%s", (uid,))
    if row.empty: st.warning("No summary data."); return
    r = row.iloc[0]
    bal  = float(r.get("total_balance",0) or 0)
    inc  = float(r.get("monthly_income",0) or 0)
    exp  = float(r.get("monthly_expense",0) or 0)
    g    = int(r.get("active_goals",0) or 0)
    b    = int(r.get("pending_bills",0) or 0)
    nw   = float(qone("SELECT fn_get_net_worth(%s)",(uid,)) or 0)

    st.markdown(f"**{_greet()}, {name}**")
    st.markdown(f"### Net Worth: ₹{nw:,.0f}")

    kpi_row([
        kpi("Total Balance",  "&#8377;" + f"{bal:,.0f}",   "var(--acc)", "all accounts"),
        kpi("Monthly Income", "&#8377;" + f"{inc:,.0f}",   "var(--ok)",  "credits this month"),
        kpi("Monthly Spend",  "&#8377;" + f"{exp:,.0f}",   "var(--err)", "debits this month"),
        kpi("Active Goals",   str(g),                       "var(--acc)", "savings targets"),
        kpi("Pending Bills",  str(b), "var(--wrn)" if b>0 else "var(--ok)", "due this cycle"),
    ])

    col_a, col_b = st.columns([3,2], gap="large")
    with col_a:
        sec_label("Recent Transactions")
        txn = qdf("SELECT txn_date,txn_type,amount,category_name,account_name,note FROM v_recent_transactions WHERE user_id=%s ORDER BY txn_date DESC LIMIT 8",(uid,))
        html_table(txn,{"txn_type":{"badge":"txn","w":"80px"},"amount":{"inr":True,"align":"right","w":"110px"},"txn_date":{"w":"160px"}})
    with col_b:
        sec_label("Goal Progress")
        gdf = qdf("SELECT goal_name,current_amount,target_amount,progress_pct,goal_status FROM v_goal_progress WHERE user_id=%s",(uid,))
        for _, g_row in gdf.iterrows():
            pct = float(g_row.get("progress_pct") or 0)
            sb = badge("active","ok") if g_row["goal_status"]=="active" else badge(str(g_row["goal_status"]),"neu")
            st.markdown(
                "<div style='background:var(--sur);border:1px solid var(--bdr);border-radius:var(--r);"
                "padding:16px;margin-bottom:10px;'>"
                "<div style='display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;'>"
                "<span style='font-size:13px;font-weight:500;color:var(--txt);'>" + str(g_row["goal_name"]) + "</span>"
                + sb + "</div>"
                "<div style='display:flex;justify-content:space-between;font-size:12px;color:var(--mut);margin-bottom:6px;'>"
                "<span>&#8377;" + f"{float(g_row['current_amount']):,.0f}" + " saved</span>"
                "<span>" + str(pct) + "%</span></div>"
                + prog_bar(pct) + "</div>",
                unsafe_allow_html=True)

def transactions_page(uid):
    page_header("Transactions", "Log and review via sp_add_transaction stored procedure")
    accounts   = qdf("SELECT account_id,account_name FROM accounts WHERE user_id=%s AND is_active=1",(uid,))
    categories = qdf("SELECT category_name FROM categories ORDER BY category_name")
    if accounts.empty or categories.empty: st.info("Database unavailable."); return

    sec_label("New Transaction")
    with st.form("add_txn", clear_on_submit=True):
        c1,c2,c3 = st.columns(3)
        account      = c1.selectbox("Account",      accounts["account_name"].tolist())
        category     = c2.selectbox("Category",     categories["category_name"].tolist())
        txn_type     = c3.selectbox("Type",         ["credit","debit"])
        c4,c5        = st.columns([1,2])
        amount       = c4.number_input("Amount", min_value=0.01, value=500.0, step=50.0)
        payment_mode = c5.selectbox("Payment Mode", ["upi","cash","card","netbanking","cheque","neft","rtgs"])
        note         = st.text_input("Note", placeholder="Optional description...")
        submitted    = st.form_submit_button("Save Transaction", use_container_width=True)

    if submitted:
        acc_id = int(accounts.loc[accounts["account_name"]==account,"account_id"].iloc[0])
        conn = get_conn()
        try:
            with conn.cursor() as cur:
                cur.execute("SET autocommit=0")
                cur.execute("CALL sp_add_transaction(%s,%s,%s,%s,%s,%s,%s,@tid,@msg)",
                            (uid,acc_id,category,txn_type,amount,note,payment_mode))
                cur.execute("SELECT @tid AS tid, @msg AS msg")
                row = cur.fetchone()
            conn.commit()
            if row and str(row.get("msg","")).startswith("OK"):
                st.success(row["msg"]); st.rerun()
            else: st.error(row.get("msg") if row else "Unknown error")
        except Exception as e:
            conn.rollback(); st.error(f"Error: {e}")
        finally:
            try:
                with conn.cursor() as cur: cur.execute("SET autocommit=1")
            except: pass

    sec_label("Recent Transactions (Last 30)")
    df = qdf("SELECT txn_date,txn_type,amount,category_name,account_name,note,payment_mode FROM v_recent_transactions WHERE user_id=%s ORDER BY txn_date DESC LIMIT 30",(uid,))
    html_table(df,{"txn_type":{"badge":"txn","w":"80px"},"amount":{"inr":True,"align":"right","w":"110px"},"txn_date":{"w":"160px"},"category_name":{"w":"140px"},"account_name":{"w":"140px"},"payment_mode":{"w":"110px"}})

def budgets_page(uid):
    page_header("Budgets","Planned vs. actual — fn_get_budget_utilization")
    bp=qdf("SELECT budget_id,budget_name,month_year,planned_amount,spent_amount,spent_pct FROM v_budget_progress WHERE user_id=%s ORDER BY month_year DESC",(uid,))
    if bp.empty: st.info("No budgets."); return
    sec_label("Budget Overview")
    cols = st.columns(min(len(bp),3),gap="large")
    for idx,(_,row) in enumerate(bp.iterrows()):
        pct=float(row.get("spent_pct") or 0)
        util=float(qone("SELECT fn_get_budget_utilization(%s)",(int(row["budget_id"]),)) or 0)
        sb=badge("Over Budget","err") if pct>=100 else badge(f"{pct:.0f}% used","acc")
        with cols[idx%3]:
            st.markdown(
                "<div style='background:var(--sur);border:1px solid var(--bdr);border-radius:var(--r);"
                "padding:20px;margin-bottom:14px;'>"
                "<div style='display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:12px;'>"
                "<div><div style='font-size:14px;font-weight:600;color:var(--txt);'>" + str(row["budget_name"]) + "</div>"
                "<div style='font-size:12px;color:var(--mut);margin-top:2px;'>" + str(row["month_year"]) + "</div></div>"
                + sb + "</div>"
                "<div style='display:flex;justify-content:space-between;font-size:13px;color:var(--mut);margin-bottom:6px;'>"
                "<span>Spent <b style='color:var(--txt);'>&#8377;" + f"{float(row['spent_amount']):,.0f}" + "</b></span>"
                "<span>of &#8377;" + f"{float(row['planned_amount']):,.0f}" + "</span></div>"
                + prog_bar(pct)
                + "<div style='font-size:11px;color:var(--mut);margin-top:8px;'>fn utilization: " + f"{util:.1f}" + "%</div></div>",
                unsafe_allow_html=True)
    sec_label("Add Budget")
    cats=qdf("SELECT category_id,category_name FROM categories ORDER BY category_name")
    with st.form("add_budget"):
        c1,c2,c3=st.columns(3)
        bname=c1.text_input("Budget Name",value="New Budget")
        mo=c2.text_input("Month (YYYY-MM)",value=datetime.now().strftime("%Y-%m"))
        amount=c3.number_input("Planned Amount",min_value=100.0,value=5000.0,step=500.0)
        cat=st.selectbox("Main Category",cats["category_name"].tolist())
        if st.form_submit_button("Create Budget",use_container_width=True):
            cid=int(cats.loc[cats["category_name"]==cat,"category_id"].iloc[0])
            if exec_sql("INSERT INTO budgets(user_id,budget_name,month_year,planned_amount) VALUES(%s,%s,%s,%s)",(uid,bname,mo,amount)):
                bid=qone("SELECT MAX(budget_id) FROM budgets WHERE user_id=%s",(uid,))
                exec_sql("INSERT INTO budget_items(budget_id,category_id,planned_amount) VALUES(%s,%s,%s)",(bid,cid,amount))
                st.success("Budget created."); st.rerun()

def goals_page(uid):
    page_header("Goals","Track savings milestones")
    gdf=qdf("SELECT * FROM v_goal_progress WHERE user_id=%s ORDER BY priority",(uid,))
    sec_label(f"Active Goals · {len(gdf)}")
    c1,c2=st.columns(2,gap="large")
    for idx,(_,g) in enumerate(gdf.iterrows()):
        pct=float(g.get("progress_pct") or 0)
        rem=float(g["target_amount"])-float(g["current_amount"])
        sb=badge("Active","ok") if g["goal_status"]=="active" else badge(str(g["goal_status"]).title(),"neu")
        with (c1 if idx%2==0 else c2):
            st.markdown(
                "<div style='background:var(--sur);border:1px solid var(--bdr);border-radius:var(--r);padding:20px;margin-bottom:12px;'>"
                "<div style='display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:10px;'>"
                "<div><div style='font-size:14px;font-weight:600;color:var(--txt);'>" + str(g["goal_name"]) + "</div>"
                "<div style='font-size:12px;color:var(--mut);margin-top:2px;'>&#8377;" + f"{rem:,.0f}" + " remaining</div></div>"
                + sb + "</div>"
                "<div style='display:flex;justify-content:space-between;font-size:13px;color:var(--mut);margin-bottom:4px;'>"
                "<span>&#8377;" + f"{float(g['current_amount']):,.0f}" + " saved</span>"
                "<span><span style='font-weight:600;color:var(--txt);'>" + str(pct) + "%</span></span></div>"
                + prog_bar(pct) + "</div>",
                unsafe_allow_html=True)
    sec_label("Add Contribution")
    with st.form("add_contrib"):
        goal_pick=st.selectbox("Goal",gdf["goal_name"].tolist() if not gdf.empty else [])
        ca=st.number_input("Amount",min_value=1.0,value=1000.0,step=100.0)
        note=st.text_input("Note",value="Monthly saving")
        if st.form_submit_button("Add Contribution",use_container_width=True):
            if not gdf.empty:
                gid=int(gdf.loc[gdf["goal_name"]==goal_pick,"goal_id"].iloc[0])
                exec_sql("INSERT INTO goal_contributions(goal_id,amount,source_note) VALUES(%s,%s,%s)",(gid,ca,note))
                st.success(f"Added."); st.rerun()

def bills_page(uid):
    page_header("Bills","Manage recurring bills — sp_mark_bill_paid")
    bills=qdf("""SELECT b.bill_id,b.bill_name,b.amount,b.due_day,b.status,p.payee_name,c.category_name
                 FROM bills b LEFT JOIN payees p ON p.payee_id=b.payee_id LEFT JOIN categories c ON c.category_id=b.category_id
                 WHERE b.user_id=%s ORDER BY b.status,b.bill_id""",(uid,))
    due=bills[bills["status"]=="due"] if not bills.empty else pd.DataFrame()
    paid=bills[bills["status"]=="paid"] if not bills.empty else pd.DataFrame()
    c1,c2=st.columns(2,gap="large")
    with c1:
        sec_label(f"Due · {len(due)}")
        html_table(due[["bill_name","amount","due_day","payee_name"]] if not due.empty else due,{"amount":{"inr":True,"force_neg":True}})
    with c2:
        sec_label(f"Paid · {len(paid)}")
        html_table(paid[["bill_name","amount","due_day"]] if not paid.empty else paid,{"amount":{"inr":True}})
    if not due.empty:
        sec_label("Mark Bill Paid (sp_mark_bill_paid)")
        accs=qdf("SELECT account_id,account_name FROM accounts WHERE user_id=%s AND is_active=1",(uid,))
        with st.form("pay_bill"):
            pick=st.selectbox("Bill",due["bill_name"].tolist())
            acc=st.selectbox("Pay from",accs["account_name"].tolist())
            method=st.selectbox("Method",["upi","cash","card","netbanking","cheque"])
            if st.form_submit_button("Pay Bill",use_container_width=True):
                bid=int(due.loc[due["bill_name"]==pick,"bill_id"].iloc[0])
                aid=int(accs.loc[accs["account_name"]==acc,"account_id"].iloc[0])
                conn=get_conn()
                try:
                    with conn.cursor() as cur:
                        cur.execute("SET @res='';")
                        cur.execute("CALL sp_mark_bill_paid(%s,%s,%s,%s,@res);",(bid,uid,aid,method))
                        cur.execute("SELECT @res AS res;"); row=cur.fetchone()
                    msg=row.get("res","") if row else ""
                    if msg.startswith("OK"): st.success(msg); st.rerun()
                    else: st.error(msg or "Failed.")
                except Exception as e: st.error(str(e))

def loans_page(uid):
    page_header("Loans & EMI","fn_calculate_emi · sp_generate_emi_schedule")
    loans=qdf("SELECT * FROM v_loan_summary WHERE user_id=%s",(uid,))
    if not loans.empty:
        for _,l in loans.iterrows():
            pct=float(l.get("repaid_pct") or 0)
            sb=badge("Active","ok") if l["status"]=="active" else badge(str(l["status"]).title(),"neu")
            st.markdown(
                "<div style='background:var(--sur);border:1px solid var(--bdr);border-radius:var(--r);padding:20px;margin-bottom:12px;'>"
                "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>"
                "<div><div style='font-size:15px;font-weight:600;color:var(--txt);'>" + str(l["lender_name"]) + "</div>"
                "<div style='font-size:12px;color:var(--mut);'>" + str(l["loan_type"]).replace("_"," ").title() + " · " + str(l["interest_rate"]) + "% p.a.</div></div>"
                + sb + "</div>"
                "<div style='display:grid;grid-template-columns:repeat(3,1fr);gap:16px;font-size:13px;margin-bottom:10px;'>"
                "<div><div style='color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:0.06em;'>Principal</div><div style='font-weight:600;margin-top:2px;'>&#8377;" + f"{float(l['principal_amount']):,.0f}" + "</div></div>"
                "<div><div style='color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:0.06em;'>Outstanding</div><div style='font-weight:600;color:var(--err);margin-top:2px;'>&#8377;" + f"{float(l['balance_remaining']):,.0f}" + "</div></div>"
                "<div><div style='color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:0.06em;'>EMI/mo</div><div style='font-weight:600;margin-top:2px;'>&#8377;" + f"{float(l['emi_amount']):,.0f}" + "</div></div>"
                "</div>" + prog_bar(pct,"var(--ok)")
                + "<div style='font-size:11px;color:var(--mut);margin-top:6px;'>" + str(pct) + "% repaid · " + str(int(l["emis_paid"])) + " EMIs paid</div></div>",
                unsafe_allow_html=True)
    sec_label("EMI Calculator (fn_calculate_emi)")
    with st.form("emi_calc"):
        c1,c2,c3=st.columns(3)
        p=c1.number_input("Principal",value=250000.0,step=10000.0)
        r=c2.number_input("Annual Rate %",value=10.5,step=0.1)
        n=c3.number_input("Tenure (months)",value=48,step=1)
        if st.form_submit_button("Calculate EMI",use_container_width=True):
            emi=qone("SELECT fn_calculate_emi(%s,%s,%s)",(p,r,int(n)))
            if emi: st.success(f"Monthly EMI = {float(emi):,.2f}")

def investments_page(uid):
    page_header("Investments","Portfolio across all platforms")
    summary=qdf("SELECT * FROM v_investment_summary WHERE user_id=%s",(uid,))
    if not summary.empty:
        ti=float(summary["total_invested"].sum() or 0)
        tv=float(summary["current_value"].sum() or 0)
        gain=tv-ti; gp=round(gain/ti*100,2) if ti else 0
        kpi_row([
            kpi("Total Invested",  "&#8377;"+f"{ti:,.0f}",  "var(--acc)","cost basis"),
            kpi("Market Value",    "&#8377;"+f"{tv:,.0f}",  "var(--ok)", "current value"),
            kpi("Unrealized P&L",  "&#8377;"+f"{gain:,.0f}","var(--ok)" if gain>=0 else "var(--err)","absolute"),
            kpi("Return",          str(gp)+"%",              "var(--ok)" if gp>=0 else "var(--err)","total return"),
        ])
    sec_label("Individual Holdings")
    html_table(qdf("""SELECT i.investment_name,i.asset_class,i.ticker_symbol,i.units_held,
        i.avg_price,i.current_price,ROUND(i.units_held*i.avg_price,2) AS cost_basis,
        ROUND(i.units_held*i.current_price,2) AS market_value,
        ROUND((i.current_price-i.avg_price)/NULLIF(i.avg_price,0)*100,2) AS gain_pct
        FROM investments i JOIN investment_accounts ia ON ia.inv_account_id=i.inv_account_id
        WHERE ia.user_id=%s ORDER BY gain_pct DESC""",(uid,)),
        {"cost_basis":{"inr":True},"market_value":{"inr":True},"gain_pct":{"pct":True}})

def insurance_page(uid):
    page_header("Insurance","Active policies and premium schedule")
    sec_label("Policies")
    
    html_table(qdf("SELECT policy_name, insurance_type, coverage_amount, premium_amount, premium_frequency, status FROM v_insurance_overview WHERE user_id=%s",(uid,)),
               {"coverage_amount":{"inr":True},"premium_amount":{"inr":True}, "status":{"badge":"status"}})
               
    sec_label("Upcoming Premiums")
    html_table(qdf("""SELECT pol.policy_name,ip.amount,ip.due_date,ip.status
                     FROM insurance_premiums ip JOIN insurance_policies pol ON pol.policy_id=ip.policy_id
                     WHERE pol.user_id=%s AND ip.status="pending" ORDER BY ip.due_date""",(uid,)),
               {"amount":{"inr":True},"status":{"badge":"status"}})

def reports_page(uid):
    page_header("Reports","Window functions, procedures & audit trail")
    mo=st.text_input("Month for summary",value=datetime.now().strftime("%Y-%m"))
    if st.button("Run sp_generate_monthly_summary"):
        call_proc("sp_generate_monthly_summary",(mo,)); st.success(f"Summary generated for {mo}.")
    
    sec_label("Monthly Trend")
    trend = qdf("SELECT month_year,income,expense,net FROM v_monthly_trend WHERE user_id=%s ORDER BY month_year",(uid,))
    if not trend.empty: 
        trend["income"] = trend["income"].astype(float)
        trend["expense"] = trend["expense"].astype(float)
        st.bar_chart(trend.set_index("month_year")[["income","expense"]],color=["#4ade80","#f87171"])
        
    sec_label("Month-over-Month (LAG)")
    html_table(qdf("""SELECT month_year,income,expense,net,
        ROUND(income-LAG(income) OVER(ORDER BY month_year),0) AS income_chg,
        ROUND(expense-LAG(expense) OVER(ORDER BY month_year),0) AS expense_chg
        FROM v_monthly_trend WHERE user_id=%s ORDER BY month_year DESC""",(uid,)),
        {"income":{"inr":True},"expense":{"inr":True},"net":{"inr":True},"income_chg":{"inr":True},"expense_chg":{"inr":True}})
    sec_label("Top Spending Categories")
    html_table(qdf("""SELECT c.category_name,SUM(t.amount) AS total,
        ROUND(SUM(t.amount)/SUM(SUM(t.amount)) OVER()*100,1) AS pct
        FROM transactions t JOIN categories c ON c.category_id=t.category_id
        WHERE t.user_id=%s AND t.txn_type="debit" GROUP BY c.category_name ORDER BY total DESC LIMIT 8""",(uid,)),
        {"total":{"inr":True},"pct":{"pct":True}})
    sec_label("Audit Log (Last 20)")
    html_table(qdf("SELECT log_id,table_name,action_name,action_ts,details FROM audit_logs WHERE user_id=%s ORDER BY action_ts DESC LIMIT 20",(uid,)))

def db_info_page():
    page_header("Database Info","43 tables · views · functions · procedures · triggers · events")
    tables  =qdf("SELECT table_name,table_rows FROM information_schema.tables WHERE table_schema='moneypal_db' AND table_type='BASE TABLE' ORDER BY table_name")
    views   =qdf("SELECT table_name FROM information_schema.views WHERE table_schema='moneypal_db'")
    procs   =qdf("SELECT routine_name,routine_type FROM information_schema.routines WHERE routine_schema='moneypal_db'")
    triggers=qdf("SELECT trigger_name,event_manipulation,event_object_table FROM information_schema.triggers WHERE trigger_schema='moneypal_db'")
    events  =qdf("SELECT event_name,status FROM information_schema.events WHERE event_schema='moneypal_db'")
    kpi_row([
        kpi("Tables",   str(len(tables)),   "var(--acc)"),
        kpi("Views",    str(len(views)),    "var(--ok)"),
        kpi("Routines", str(len(procs)),    "var(--acc)"),
        kpi("Triggers", str(len(triggers)), "var(--wrn)"),
        kpi("Events",   str(len(events)),   "var(--acc)"),
    ])
    c1,c2=st.columns(2,gap="large")
    with c1: sec_label("Tables"); html_table(tables)
    with c2: sec_label("Stored Routines"); html_table(procs)
    sec_label("Triggers"); html_table(triggers)

if st.session_state.user_id is None:
    login_screen()
else:
    page = render_sidebar(st.session_state.full_name)
    uid  = st.session_state.user_id
    if   page == "Dashboard":    dashboard(uid)
    elif page == "Transactions": transactions_page(uid)
    elif page == "Budgets":      budgets_page(uid)
    elif page == "Goals":        goals_page(uid)
    elif page == "Bills":        bills_page(uid)
    elif page == "Loans & EMI":  loans_page(uid)
    elif page == "Investments":  investments_page(uid)
    elif page == "Insurance":    insurance_page(uid)
    elif page == "Reports":      reports_page(uid)
    else:                        db_info_page()