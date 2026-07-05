USE moneypal_db;

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_add_transaction$$
CREATE PROCEDURE sp_add_transaction(
    IN  p_user_id       INT,
    IN  p_account_id    INT,
    IN  p_category_name VARCHAR(80),
    IN  p_txn_type      ENUM('credit','debit'),
    IN  p_amount        DECIMAL(12,2),
    IN  p_note          VARCHAR(255),
    IN  p_payment_mode  VARCHAR(20),
    OUT p_txn_id        INT,
    OUT p_status_msg    VARCHAR(200)
) 
sp_add_transaction: BEGIN
    DECLARE v_cat_id    INT DEFAULT NULL;
    DECLARE v_balance   DECIMAL(14,2);
    DECLARE v_ref       VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_txn_id     = -1;
        SET p_status_msg = 'ERROR: Transaction failed, rolled back.';
    END;
    IF p_amount <= 0 THEN
        SET p_txn_id     = -1;
        SET p_status_msg = 'ERROR: Amount must be positive.';
        LEAVE sp_add_transaction;
    END IF;
    SELECT category_id INTO v_cat_id
    FROM categories WHERE category_name = p_category_name LIMIT 1;

    IF v_cat_id IS NULL THEN
        SET p_txn_id     = -1;
        SET p_status_msg = CONCAT('ERROR: Category not found: ', p_category_name);
        LEAVE sp_add_transaction;
    END IF;
    SELECT balance INTO v_balance FROM accounts WHERE account_id = p_account_id LIMIT 1;
    IF p_txn_type = 'debit' AND v_balance < p_amount THEN
        SET p_txn_id     = -1;
        SET p_status_msg = 'ERROR: Insufficient account balance.';
        LEAVE sp_add_transaction;
    END IF;

    START TRANSACTION;
    SET v_ref = CONCAT('TXN-', DATE_FORMAT(NOW(),'%Y%m%d'), '-', LPAD(FLOOR(RAND()*99999),5,'0'));
    INSERT INTO transactions
        (user_id, account_id, category_id, txn_type, amount, note, payment_mode, reference_no)
    VALUES
        (p_user_id, p_account_id, v_cat_id, p_txn_type, p_amount, p_note, p_payment_mode, v_ref);

    SET p_txn_id = LAST_INSERT_ID();
    IF p_txn_type = 'credit' THEN
        UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_account_id;
    ELSE
        UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_account_id;
    END IF;
    INSERT INTO audit_logs (user_id, table_name, action_name, new_values, details)
    VALUES (p_user_id, 'transactions', 'INSERT',
            JSON_OBJECT('txn_id', p_txn_id, 'amount', p_amount, 'type', p_txn_type),
            CONCAT(p_txn_type, ' ₹', p_amount, ' via ', p_payment_mode));

    COMMIT;

    SET p_status_msg = CONCAT('OK: Transaction saved. ID=', p_txn_id, ' Ref=', v_ref);
END sp_add_transaction$$
DROP PROCEDURE IF EXISTS sp_generate_monthly_summary$$
CREATE PROCEDURE sp_generate_monthly_summary(IN p_month_year CHAR(7))
BEGIN
    DECLARE v_uid         INT;
    DECLARE v_income      DECIMAL(14,2);
    DECLARE v_expense     DECIMAL(14,2);
    DECLARE v_savings     DECIMAL(14,2);
    DECLARE v_rate        DECIMAL(5,2);
    DECLARE v_done        INT DEFAULT 0;
    DECLARE cur_users CURSOR FOR
        SELECT user_id FROM app_users WHERE is_active = 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_users;

    user_loop: LOOP
        FETCH cur_users INTO v_uid;
        IF v_done = 1 THEN
            LEAVE user_loop;
        END IF;
        SELECT
            COALESCE(SUM(CASE WHEN txn_type='credit' THEN amount ELSE 0 END), 0),
            COALESCE(SUM(CASE WHEN txn_type='debit'  THEN amount ELSE 0 END), 0)
        INTO v_income, v_expense
        FROM transactions
        WHERE user_id = v_uid
        AND   DATE_FORMAT(txn_date, '%Y-%m') = p_month_year;

        SET v_savings = v_income - v_expense;
        SET v_rate    = IF(v_income > 0, ROUND(v_savings / v_income * 100, 2), 0.00);
        INSERT INTO monthly_summaries
            (user_id, month_year, total_income, total_expense, net_savings, savings_rate)
        VALUES
            (v_uid, p_month_year, v_income, v_expense, v_savings, v_rate)
        ON DUPLICATE KEY UPDATE
            total_income  = VALUES(total_income),
            total_expense = VALUES(total_expense),
            net_savings   = VALUES(net_savings),
            savings_rate  = VALUES(savings_rate),
            generated_at  = NOW();

    END LOOP user_loop;

    CLOSE cur_users;

    SELECT CONCAT('Monthly summary generated for ', p_month_year) AS result;
END$$
DROP PROCEDURE IF EXISTS sp_check_budget_alerts$$
CREATE PROCEDURE sp_check_budget_alerts()
BEGIN
    DECLARE v_budget_id   INT;
    DECLARE v_user_id     INT;
    DECLARE v_bname       VARCHAR(100);
    DECLARE v_util_pct    DECIMAL(6,2);
    DECLARE v_done        INT DEFAULT 0;
    DECLARE v_alerts_sent INT DEFAULT 0;

    DECLARE cur_budgets CURSOR FOR
        SELECT bp.budget_id, bp.user_id, bp.budget_name, bp.spent_pct
        FROM   v_budget_progress bp
        WHERE  bp.month_year = DATE_FORMAT(NOW(),'%Y-%m')
        AND    bp.spent_pct  >= 80;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_budgets;

    budget_loop: LOOP
        FETCH cur_budgets INTO v_budget_id, v_user_id, v_bname, v_util_pct;
        IF v_done = 1 THEN LEAVE budget_loop; END IF;
        IF NOT EXISTS (
            SELECT 1 FROM notifications
            WHERE user_id = v_user_id
            AND   notification_type = 'budget'
            AND   message LIKE CONCAT('%', v_bname, '%')
            AND   DATE(created_at) = CURDATE()
        ) THEN
            INSERT INTO notifications (user_id, message, notification_type)
            VALUES (
                v_user_id,
                CONCAT('Budget Alert: "', v_bname, '" is ', v_util_pct, '% utilised'),
                'budget'
            );
            SET v_alerts_sent = v_alerts_sent + 1;
        END IF;

    END LOOP budget_loop;

    CLOSE cur_budgets;

    SELECT CONCAT(v_alerts_sent, ' budget alert(s) sent.') AS result;
END$$
DROP PROCEDURE IF EXISTS sp_generate_emi_schedule$$
CREATE PROCEDURE sp_generate_emi_schedule(IN p_loan_id INT)
sp_generate_emi_schedule: BEGIN
    DECLARE v_principal   DECIMAL(14,2);
    DECLARE v_rate        DECIMAL(5,2);
    DECLARE v_emi         DECIMAL(10,2);
    DECLARE v_months      INT;
    DECLARE v_start_date  DATE;
    DECLARE v_balance     DECIMAL(14,2);
    DECLARE v_interest    DECIMAL(10,2);
    DECLARE v_principal_c DECIMAL(10,2);
    DECLARE v_i           INT DEFAULT 1;
    DECLARE v_due_date    DATE;
    DECLARE v_monthly_rate DECIMAL(12,8);
    SELECT principal_amount, interest_rate, emi_amount, tenure_months, start_date
    INTO   v_principal, v_rate, v_emi, v_months, v_start_date
    FROM   loans WHERE loan_id = p_loan_id;

    IF v_principal IS NULL THEN
        SELECT 'ERROR: Loan not found.' AS result;
        LEAVE sp_generate_emi_schedule;
    END IF;

    SET v_monthly_rate = v_rate / 12 / 100;
    SET v_balance      = v_principal;
    DELETE FROM loan_emi_schedule WHERE loan_id = p_loan_id;

    WHILE v_i <= v_months AND v_balance > 0 DO
        SET v_due_date    = DATE_ADD(v_start_date, INTERVAL v_i MONTH);
        SET v_interest    = ROUND(v_balance * v_monthly_rate, 2);
        SET v_principal_c = LEAST(ROUND(v_emi - v_interest, 2), v_balance);
        SET v_balance     = ROUND(v_balance - v_principal_c, 2);

        INSERT INTO loan_emi_schedule
            (loan_id, emi_number, due_date, emi_amount, principal_component, interest_component, balance_after, status)
        VALUES
            (p_loan_id, v_i, v_due_date, v_emi, v_principal_c, v_interest, v_balance,
             IF(v_due_date < CURDATE(), 'paid', 'pending'));

        SET v_i = v_i + 1;
    END WHILE;

    SELECT CONCAT('EMI schedule generated: ', v_months, ' instalments for loan #', p_loan_id) AS result;
END sp_generate_emi_schedule$$
DROP PROCEDURE IF EXISTS sp_mark_bill_paid$$
CREATE PROCEDURE sp_mark_bill_paid(
    IN  p_bill_id       INT,
    IN  p_user_id       INT,
    IN  p_account_id    INT,
    IN  p_payment_method VARCHAR(20),
    OUT p_result        VARCHAR(200)
)
sp_mark_bill_paid: BEGIN
    DECLARE v_amount   DECIMAL(12,2);
    DECLARE v_bname    VARCHAR(100);
    DECLARE v_cat_id   INT;
    DECLARE v_txn_id   INT;
    DECLARE v_ref      VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Could not mark bill as paid.';
    END;

    SELECT amount, bill_name, category_id
    INTO   v_amount, v_bname, v_cat_id
    FROM   bills WHERE bill_id = p_bill_id AND user_id = p_user_id;

    IF v_amount IS NULL THEN
        SET p_result = 'ERROR: Bill not found.';
        LEAVE sp_mark_bill_paid;
    END IF;

    START TRANSACTION;

    SET v_ref = CONCAT('BILL-', p_bill_id, '-', DATE_FORMAT(NOW(),'%Y%m%d'));
    INSERT INTO transactions
        (user_id, account_id, category_id, txn_type, amount, note, payment_mode, reference_no)
    VALUES
        (p_user_id, p_account_id, COALESCE(v_cat_id,20), 'debit',
         v_amount, CONCAT('Bill payment: ', v_bname), p_payment_method, v_ref);

    SET v_txn_id = LAST_INSERT_ID();
    UPDATE accounts SET balance = balance - v_amount WHERE account_id = p_account_id;
    INSERT INTO bill_payments (bill_id, transaction_id, paid_on, amount, payment_method)
    VALUES (p_bill_id, v_txn_id, CURDATE(), v_amount, p_payment_method);
    UPDATE bills SET status = 'paid' WHERE bill_id = p_bill_id;
    INSERT INTO audit_logs (user_id, table_name, action_name, details)
    VALUES (p_user_id, 'bills', 'UPDATE', CONCAT('Paid bill: ', v_bname, ' ₹', v_amount));

    COMMIT;

    SET p_result = CONCAT('OK: Bill "', v_bname, '" marked as paid. TxnID=', v_txn_id);
END sp_mark_bill_paid$$
DROP PROCEDURE IF EXISTS sp_contribution_report$$
CREATE PROCEDURE sp_contribution_report(IN p_user_id INT)
BEGIN
    DECLARE v_goal_id     INT;
    DECLARE v_goal_name   VARCHAR(100);
    DECLARE v_target      DECIMAL(12,2);
    DECLARE v_current     DECIMAL(12,2);
    DECLARE v_total_contrib DECIMAL(12,2);
    DECLARE v_contrib_cnt INT;
    DECLARE v_done        INT DEFAULT 0;

    DECLARE cur_goals CURSOR FOR
        SELECT goal_id, goal_name, target_amount, current_amount
        FROM   goals
        WHERE  user_id = p_user_id AND goal_status = 'active'
        ORDER  BY priority;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DROP TEMPORARY TABLE IF EXISTS tmp_goal_report;
    CREATE TEMPORARY TABLE tmp_goal_report (
        goal_name      VARCHAR(100),
        target         DECIMAL(12,2),
        current_saved  DECIMAL(12,2),
        progress_pct   DECIMAL(5,2),
        total_contrib  DECIMAL(12,2),
        contrib_count  INT
    );

    OPEN cur_goals;

    goal_loop: LOOP
        FETCH cur_goals INTO v_goal_id, v_goal_name, v_target, v_current;
        IF v_done = 1 THEN LEAVE goal_loop; END IF;
        SELECT COALESCE(SUM(amount),0), COALESCE(COUNT(*),0)
        INTO   v_total_contrib, v_contrib_cnt
        FROM   goal_contributions
        WHERE  goal_id = v_goal_id;

        INSERT INTO tmp_goal_report VALUES (
            v_goal_name,
            v_target,
            v_current,
            ROUND(v_current / NULLIF(v_target,0) * 100, 2),
            v_total_contrib,
            v_contrib_cnt
        );

    END LOOP goal_loop;

    CLOSE cur_goals;

    SELECT * FROM tmp_goal_report ORDER BY progress_pct DESC;
    DROP TEMPORARY TABLE IF EXISTS tmp_goal_report;
END$$

DELIMITER ;