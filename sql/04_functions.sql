USE moneypal_db;

DELIMITER $$
DROP FUNCTION IF EXISTS fn_get_user_balance$$
CREATE FUNCTION fn_get_user_balance(p_user_id INT)
RETURNS DECIMAL(14,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_balance DECIMAL(14,2) DEFAULT 0.00;
    SELECT COALESCE(SUM(balance), 0.00)
    INTO   v_balance
    FROM   accounts
    WHERE  user_id   = p_user_id
    AND    is_active = 1;
    RETURN v_balance;
END$$
DROP FUNCTION IF EXISTS fn_get_monthly_savings_rate$$
CREATE FUNCTION fn_get_monthly_savings_rate(p_user_id INT, p_month_year CHAR(7))
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_income  DECIMAL(14,2) DEFAULT 0.00;
    DECLARE v_expense DECIMAL(14,2) DEFAULT 0.00;
    DECLARE v_rate    DECIMAL(5,2)  DEFAULT 0.00;

    SELECT
        SUM(CASE WHEN txn_type='credit' THEN amount ELSE 0 END),
        SUM(CASE WHEN txn_type='debit'  THEN amount ELSE 0 END)
    INTO v_income, v_expense
    FROM transactions
    WHERE user_id = p_user_id
    AND   DATE_FORMAT(txn_date,'%Y-%m') = p_month_year;

    IF v_income > 0 THEN
        SET v_rate = ROUND((v_income - v_expense) / v_income * 100, 2);
    END IF;

    RETURN v_rate;
END$$
DROP FUNCTION IF EXISTS fn_get_goal_progress_pct$$
CREATE FUNCTION fn_get_goal_progress_pct(p_goal_id INT)
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_current DECIMAL(12,2) DEFAULT 0;
    DECLARE v_target  DECIMAL(12,2) DEFAULT 0;

    SELECT current_amount, target_amount
    INTO   v_current, v_target
    FROM   goals
    WHERE  goal_id = p_goal_id;

    IF v_target = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND(LEAST(v_current / v_target * 100, 100.00), 2);
END$$
DROP FUNCTION IF EXISTS fn_calculate_emi$$
CREATE FUNCTION fn_calculate_emi(
    p_principal    DECIMAL(14,2),
    p_annual_rate  DECIMAL(5,2),
    p_months       INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_monthly_rate DECIMAL(12,8);
    DECLARE v_emi          DECIMAL(10,2);
    DECLARE v_factor       DECIMAL(20,8);

    SET v_monthly_rate = p_annual_rate / 12 / 100;

    IF v_monthly_rate = 0 THEN
        RETURN ROUND(p_principal / p_months, 2);
    END IF;

    SET v_factor = POW(1 + v_monthly_rate, p_months);
    SET v_emi    = ROUND(p_principal * v_monthly_rate * v_factor / (v_factor - 1), 2);

    RETURN v_emi;
END$$
DROP FUNCTION IF EXISTS fn_get_budget_utilization$$
CREATE FUNCTION fn_get_budget_utilization(p_budget_id INT)
RETURNS DECIMAL(6,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_planned DECIMAL(12,2) DEFAULT 0;
    DECLARE v_spent   DECIMAL(12,2) DEFAULT 0;

    SELECT b.planned_amount,
           COALESCE(SUM(CASE WHEN t.txn_type='debit' THEN t.amount ELSE 0 END), 0)
    INTO   v_planned, v_spent
    FROM   budgets b
    LEFT JOIN budget_items bi ON bi.budget_id   = b.budget_id
    LEFT JOIN transactions t  ON t.user_id      = b.user_id
        AND t.category_id = bi.category_id
        AND DATE_FORMAT(t.txn_date,'%Y-%m') = b.month_year
    WHERE b.budget_id = p_budget_id
    GROUP BY b.budget_id, b.planned_amount;

    IF v_planned = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND(v_spent / v_planned * 100, 2);
END$$
DROP FUNCTION IF EXISTS fn_get_net_worth$$
CREATE FUNCTION fn_get_net_worth(p_user_id INT)
RETURNS DECIMAL(16,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_bank_balance   DECIMAL(14,2) DEFAULT 0;
    DECLARE v_investment_val DECIMAL(14,2) DEFAULT 0;
    DECLARE v_loan_liability DECIMAL(14,2) DEFAULT 0;
    DECLARE v_net_worth      DECIMAL(16,2);
    SELECT COALESCE(SUM(GREATEST(balance, 0)), 0)
    INTO   v_bank_balance
    FROM   accounts
    WHERE  user_id  = p_user_id AND is_active = 1;
    SELECT COALESCE(SUM(i.units_held * i.current_price), 0)
    INTO   v_investment_val
    FROM   investments i
    JOIN   investment_accounts ia ON ia.inv_account_id = i.inv_account_id
    WHERE  ia.user_id = p_user_id;
    SELECT COALESCE(SUM(balance_remaining), 0)
    INTO   v_loan_liability
    FROM   loans
    WHERE  user_id = p_user_id AND status = 'active';

    SET v_net_worth = v_bank_balance + v_investment_val - v_loan_liability;

    RETURN v_net_worth;
END$$

DELIMITER ;