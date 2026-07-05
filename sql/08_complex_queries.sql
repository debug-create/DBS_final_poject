USE moneypal_db;
SELECT
    user_id,
    category_name,
    month_year,
    total_amount,
    ROUND(AVG(total_amount) OVER (
        PARTITION BY user_id, category_name
        ORDER BY month_year
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3m_avg
FROM v_category_spend
ORDER BY user_id, category_name, month_year;
SELECT
    c.category_name,
    SUM(t.amount)                                        AS total_spend,
    ROUND(SUM(t.amount) / SUM(SUM(t.amount)) OVER () * 100, 2) AS pct_of_total
FROM transactions t
JOIN categories c ON c.category_id = t.category_id
WHERE t.txn_type = 'debit' AND t.user_id = 1
GROUP BY c.category_name
ORDER BY total_spend DESC
LIMIT 5;
SELECT
    month_year,
    expense,
    LAG(expense) OVER (ORDER BY month_year)            AS prev_month,
    ROUND(expense - LAG(expense) OVER (ORDER BY month_year), 2) AS change_abs,
    ROUND(
        (expense - LAG(expense) OVER (ORDER BY month_year))
        / NULLIF(LAG(expense) OVER (ORDER BY month_year), 0) * 100, 2
    ) AS change_pct
FROM v_monthly_trend
WHERE user_id = 1
ORDER BY month_year;
SELECT
    g.goal_name,
    g.target_amount,
    g.current_amount,
    fn_get_goal_progress_pct(g.goal_id) AS progress_pct,
    ROUND(
        AVG(gc.amount)
    ) AS avg_monthly_contribution,
    CEIL(
        (g.target_amount - g.current_amount)
        / NULLIF(AVG(gc.amount), 0)
    ) AS months_to_completion
FROM goals g
JOIN goal_contributions gc ON gc.goal_id = g.goal_id
WHERE g.user_id = 1 AND g.goal_status = 'active'
GROUP BY g.goal_id, g.goal_name, g.target_amount, g.current_amount;
SELECT
    u.user_id,
    u.full_name,
    fn_get_user_balance(u.user_id)    AS bank_balance,
    fn_get_net_worth(u.user_id)       AS net_worth,
    fn_get_monthly_savings_rate(u.user_id, DATE_FORMAT(NOW(),'%Y-%m')) AS savings_rate_pct
FROM app_users u;
SELECT
    bp.budget_name,
    bp.month_year,
    bp.planned_amount,
    bp.spent_amount,
    bp.spent_pct,
    CASE
        WHEN bp.spent_pct >= 100 THEN 'OVER BUDGET'
        WHEN bp.spent_pct >= 85  THEN 'CRITICAL'
        WHEN bp.spent_pct >= 70  THEN 'WARNING'
        ELSE                           'ON TRACK'
    END AS risk_status,
    fn_get_budget_utilization(bp.budget_id) AS fn_utilization_pct
FROM v_budget_progress bp
WHERE bp.user_id = 1;
SELECT
    ls.emi_number,
    ls.due_date,
    ls.emi_amount,
    ls.principal_component,
    ls.interest_component,
    ls.balance_after,
    ls.status,
    SUM(ls.interest_component)   OVER (ORDER BY ls.emi_number) AS cumulative_interest,
    SUM(ls.principal_component)  OVER (ORDER BY ls.emi_number) AS cumulative_principal
FROM loan_emi_schedule ls
WHERE ls.loan_id = 1
ORDER BY ls.emi_number;
SELECT
    DAYNAME(txn_date)     AS day_of_week,
    HOUR(txn_date)        AS hour_of_day,
    COUNT(*)              AS txn_count,
    SUM(amount)           AS total_amount,
    AVG(amount)           AS avg_amount
FROM transactions
WHERE user_id = 1 AND txn_type = 'debit'
GROUP BY day_of_week, hour_of_day
ORDER BY txn_count DESC;
SELECT
    m.merchant_name,
    m.risk_score,
    m.trust_level,
    COUNT(t.transaction_id) AS txn_count,
    SUM(t.amount)           AS total_spent,
    MAX(t.amount)           AS max_single_txn
FROM merchant_scores m
JOIN transactions t ON t.merchant_id = m.merchant_id
WHERE t.user_id = 1 AND m.risk_score > 30
GROUP BY m.merchant_id, m.merchant_name, m.risk_score, m.trust_level
ORDER BY m.risk_score DESC, total_spent DESC;
SELECT
    i.investment_name,
    i.asset_class,
    i.ticker_symbol,
    i.units_held,
    i.avg_price,
    i.current_price,
    ROUND(i.units_held * i.avg_price, 2)     AS cost_basis,
    ROUND(i.units_held * i.current_price, 2) AS market_value,
    ROUND(i.units_held * (i.current_price - i.avg_price), 2) AS unrealized_gain,
    ROUND((i.current_price - i.avg_price) / NULLIF(i.avg_price, 0) * 100, 2) AS gain_pct
FROM investments i
JOIN investment_accounts ia ON ia.inv_account_id = i.inv_account_id
WHERE ia.user_id = 1
ORDER BY gain_pct DESC;
SELECT
    cf.forecast_month,
    cf.expected_income,
    cf.expected_expense,
    ms.total_income                            AS actual_income,
    ms.total_expense                           AS actual_expense,
    cf.expected_income  - ms.total_income      AS income_variance,
    cf.expected_expense - ms.total_expense     AS expense_variance,
    cf.confidence_score
FROM cashflow_forecasts cf
LEFT JOIN monthly_summaries ms
    ON ms.user_id = cf.user_id
    AND ms.month_year = cf.forecast_month
WHERE cf.user_id = 1
ORDER BY cf.forecast_month;
WITH RECURSIVE emi_cte AS (
    SELECT
        1                AS emi_num,
        250000.00        AS balance,
        10.5             AS annual_rate
    UNION ALL
    SELECT
        emi_num + 1,
        ROUND(balance - (fn_calculate_emi(250000, 10.5, 48) - balance * (annual_rate / 12 / 100)), 2),
        annual_rate
    FROM emi_cte
    WHERE emi_num < 5
)
SELECT
    emi_num,
    balance,
    fn_calculate_emi(250000, 10.5, 48) AS emi_amount
FROM emi_cte;