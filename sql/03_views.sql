USE moneypal_db;
CREATE OR REPLACE VIEW v_recent_transactions AS
SELECT
    t.transaction_id,
    t.user_id,
    t.txn_date,
    t.txn_type,
    t.amount,
    t.note,
    t.payment_mode,
    t.reference_no,
    t.is_reconciled,
    c.category_name,
    c.category_kind,
    sc.subcategory_name,
    a.account_name,
    p.payee_name,
    m.merchant_name,
    m.risk_score
FROM transactions t
JOIN categories c     ON c.category_id    = t.category_id
JOIN accounts a       ON a.account_id     = t.account_id
LEFT JOIN subcategories sc ON sc.subcategory_id = t.subcategory_id
LEFT JOIN payees p        ON p.payee_id   = t.payee_id
LEFT JOIN merchant_scores m ON m.merchant_id = t.merchant_id;
CREATE OR REPLACE VIEW v_budget_progress AS
SELECT
    b.budget_id,
    b.user_id,
    b.budget_name,
    b.month_year,
    b.planned_amount,
    COALESCE(SUM(CASE WHEN t.txn_type='debit' THEN t.amount ELSE 0 END),0) AS spent_amount,
    ROUND(
        COALESCE(SUM(CASE WHEN t.txn_type='debit' THEN t.amount ELSE 0 END),0)
        / NULLIF(b.planned_amount,0) * 100, 1
    ) AS spent_pct,
    b.planned_amount - COALESCE(SUM(CASE WHEN t.txn_type='debit' THEN t.amount ELSE 0 END),0) AS remaining
FROM budgets b
LEFT JOIN budget_items bi ON bi.budget_id  = b.budget_id
LEFT JOIN transactions t  ON t.user_id     = b.user_id
    AND t.category_id = bi.category_id
    AND DATE_FORMAT(t.txn_date,'%Y-%m') = b.month_year
    AND t.txn_type = 'debit'
GROUP BY b.budget_id, b.user_id, b.budget_name, b.month_year, b.planned_amount;
CREATE OR REPLACE VIEW v_goal_progress AS
SELECT
    g.goal_id,
    g.user_id,
    g.goal_name,
    g.target_amount,
    g.current_amount,
    ROUND(g.current_amount / NULLIF(g.target_amount,0) * 100, 1) AS progress_pct,
    g.target_amount - g.current_amount AS remaining_amount,
    g.target_date,
    g.goal_status,
    g.priority,
    DATEDIFF(g.target_date, CURDATE()) AS days_remaining
FROM goals g;
CREATE OR REPLACE VIEW v_dashboard_summary AS
SELECT
    u.user_id,
    COALESCE((SELECT SUM(balance) FROM accounts a WHERE a.user_id=u.user_id AND a.is_active=1),0) AS total_balance,
    COALESCE((SELECT SUM(amount) FROM transactions t
              WHERE t.user_id=u.user_id AND txn_type='credit'
              AND DATE_FORMAT(txn_date,'%Y-%m')=DATE_FORMAT(NOW(),'%Y-%m')),0) AS monthly_income,
    COALESCE((SELECT SUM(amount) FROM transactions t
              WHERE t.user_id=u.user_id AND txn_type='debit'
              AND DATE_FORMAT(txn_date,'%Y-%m')=DATE_FORMAT(NOW(),'%Y-%m')),0) AS monthly_expense,
    COALESCE((SELECT COUNT(*) FROM goals g WHERE g.user_id=u.user_id AND g.goal_status='active'),0) AS active_goals,
    COALESCE((SELECT COUNT(*) FROM bills b WHERE b.user_id=u.user_id AND b.status='due'),0) AS pending_bills,
    COALESCE((SELECT COUNT(*) FROM notifications n WHERE n.user_id=u.user_id AND n.is_read=0),0) AS unread_notifications
FROM app_users u;
CREATE OR REPLACE VIEW v_loan_summary AS
SELECT
    l.loan_id,
    l.user_id,
    l.lender_name,
    l.loan_type,
    l.principal_amount,
    l.interest_rate,
    l.emi_amount,
    l.balance_remaining,
    l.status,
    ROUND((l.principal_amount - l.balance_remaining) / NULLIF(l.principal_amount,0) * 100, 1) AS repaid_pct,
    COALESCE((SELECT COUNT(*) FROM loan_payments lp WHERE lp.loan_id=l.loan_id),0) AS emis_paid,
    COALESCE((SELECT SUM(amount) FROM loan_payments lp WHERE lp.loan_id=l.loan_id),0) AS total_paid
FROM loans l;
CREATE OR REPLACE VIEW v_investment_summary AS
SELECT
    ia.inv_account_id,
    ia.user_id,
    ia.platform_name,
    ia.account_name,
    ia.risk_profile,
    COUNT(i.investment_id)       AS holdings_count,
    SUM(i.units_held * i.avg_price)     AS total_invested,
    SUM(i.units_held * i.current_price) AS current_value,
    SUM(i.units_held * (i.current_price - i.avg_price)) AS unrealized_gain,
    ROUND(SUM(i.units_held * (i.current_price - i.avg_price))
          / NULLIF(SUM(i.units_held * i.avg_price),0) * 100, 2) AS gain_pct
FROM investment_accounts ia
LEFT JOIN investments i ON i.inv_account_id = ia.inv_account_id
GROUP BY ia.inv_account_id, ia.user_id, ia.platform_name, ia.account_name, ia.risk_profile;
CREATE OR REPLACE VIEW v_category_spend AS
SELECT
    t.user_id,
    DATE_FORMAT(t.txn_date,'%Y-%m') AS month_year,
    c.category_id,
    c.category_name,
    c.category_kind,
    COUNT(t.transaction_id)         AS txn_count,
    SUM(t.amount)                   AS total_amount,
    AVG(t.amount)                   AS avg_amount,
    MAX(t.amount)                   AS max_amount
FROM transactions t
JOIN categories c ON c.category_id = t.category_id
WHERE t.txn_type = 'debit'
GROUP BY t.user_id, month_year, c.category_id, c.category_name, c.category_kind;
CREATE OR REPLACE VIEW v_upcoming_bills AS
SELECT
    b.bill_id,
    b.user_id,
    b.bill_name,
    b.amount,
    b.due_day,
    b.status,
    b.auto_pay,
    p.payee_name,
    c.category_name,
    CASE
        WHEN DAY(CURDATE()) <= b.due_day
            THEN DATE(DATE_FORMAT(CURDATE(),'%Y-%m-01') + INTERVAL (b.due_day - 1) DAY)
        ELSE
            DATE(DATE_FORMAT(CURDATE() + INTERVAL 1 MONTH,'%Y-%m-01') + INTERVAL (b.due_day - 1) DAY)
    END AS next_due_date
FROM bills b
LEFT JOIN payees p    ON p.payee_id    = b.payee_id
LEFT JOIN categories c ON c.category_id = b.category_id
WHERE b.status IN ('due','overdue');
CREATE OR REPLACE VIEW v_monthly_trend AS
SELECT
    t.user_id,
    DATE_FORMAT(t.txn_date,'%Y-%m') AS month_year,
    SUM(CASE WHEN t.txn_type='credit' THEN t.amount ELSE 0 END) AS income,
    SUM(CASE WHEN t.txn_type='debit'  THEN t.amount ELSE 0 END) AS expense,
    SUM(CASE WHEN t.txn_type='credit' THEN t.amount ELSE -t.amount END) AS net
FROM transactions t
GROUP BY t.user_id, month_year
ORDER BY t.user_id, month_year;
CREATE OR REPLACE VIEW v_insurance_overview AS
SELECT
    ip.policy_id,
    ip.user_id,
    ip.policy_name,
    ip.insurance_type,
    ip.provider_name,
    ip.policy_number,
    ip.premium_amount,
    ip.premium_frequency,
    ip.coverage_amount,
    ip.status,
    COALESCE((SELECT COUNT(*) FROM insurance_premiums pr WHERE pr.policy_id=ip.policy_id AND pr.status='paid'),0) AS premiums_paid,
    COALESCE((SELECT SUM(amount) FROM insurance_premiums pr WHERE pr.policy_id=ip.policy_id AND pr.status='paid'),0) AS total_paid
FROM insurance_policies ip;