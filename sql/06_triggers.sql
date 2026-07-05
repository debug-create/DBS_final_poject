USE moneypal_db;

DELIMITER $$
DROP TRIGGER IF EXISTS trg_after_transaction_insert$$
CREATE TRIGGER trg_after_transaction_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (user_id, table_name, action_name, new_values, details)
    VALUES (
        NEW.user_id,
        'transactions',
        'INSERT',
        JSON_OBJECT(
            'transaction_id', NEW.transaction_id,
            'txn_type',       NEW.txn_type,
            'amount',         NEW.amount,
            'category_id',    NEW.category_id,
            'account_id',     NEW.account_id
        ),
        CONCAT(NEW.txn_type, ' ₹', NEW.amount, ' mode:', NEW.payment_mode)
    );
    IF NEW.txn_type = 'debit' AND NEW.amount > 5000 THEN
        INSERT INTO notifications (user_id, message, notification_type)
        VALUES (
            NEW.user_id,
            CONCAT('High-value debit: ₹', NEW.amount, ' (', IFNULL(NEW.note,''), ')'),
            'alert'
        );
    END IF;
    IF NEW.txn_type = 'credit' AND NEW.amount >= 10000 THEN
        INSERT INTO notifications (user_id, message, notification_type)
        VALUES (
            NEW.user_id,
            CONCAT('Credit received: ₹', FORMAT(NEW.amount,0)),
            'income'
        );
    END IF;
END$$
DROP TRIGGER IF EXISTS trg_after_transaction_update$$
CREATE TRIGGER trg_after_transaction_update
AFTER UPDATE ON transactions
FOR EACH ROW
BEGIN
    DECLARE v_delta DECIMAL(12,2) DEFAULT 0;
    IF OLD.txn_type = 'credit' THEN
        SET v_delta = v_delta - OLD.amount;
    ELSE
        SET v_delta = v_delta + OLD.amount;
    END IF;
    IF NEW.txn_type = 'credit' THEN
        SET v_delta = v_delta + NEW.amount;
    ELSE
        SET v_delta = v_delta - NEW.amount;
    END IF;
    IF v_delta <> 0 OR OLD.account_id <> NEW.account_id THEN
        IF OLD.account_id <> NEW.account_id THEN
            UPDATE accounts
            SET    balance = balance + IF(OLD.txn_type='credit', -OLD.amount, OLD.amount)
            WHERE  account_id = OLD.account_id;

            UPDATE accounts
            SET    balance = balance + IF(NEW.txn_type='credit', NEW.amount, -NEW.amount)
            WHERE  account_id = NEW.account_id;
        ELSE
            UPDATE accounts SET balance = balance + v_delta WHERE account_id = NEW.account_id;
        END IF;
    END IF;
    INSERT INTO audit_logs (user_id, table_name, action_name, old_values, new_values, details)
    VALUES (
        NEW.user_id, 'transactions', 'UPDATE',
        JSON_OBJECT('amount', OLD.amount, 'txn_type', OLD.txn_type),
        JSON_OBJECT('amount', NEW.amount, 'txn_type', NEW.txn_type),
        CONCAT('Transaction #', NEW.transaction_id, ' updated')
    );
END$$
DROP TRIGGER IF EXISTS trg_after_transaction_delete$$
CREATE TRIGGER trg_after_transaction_delete
AFTER DELETE ON transactions
FOR EACH ROW
BEGIN
    IF OLD.txn_type = 'credit' THEN
        UPDATE accounts SET balance = balance - OLD.amount WHERE account_id = OLD.account_id;
    ELSE
        UPDATE accounts SET balance = balance + OLD.amount WHERE account_id = OLD.account_id;
    END IF;

    INSERT INTO audit_logs (user_id, table_name, action_name, old_values, details)
    VALUES (
        OLD.user_id, 'transactions', 'DELETE',
        JSON_OBJECT('transaction_id', OLD.transaction_id, 'amount', OLD.amount),
        CONCAT('Transaction #', OLD.transaction_id, ' deleted')
    );
END$$
DROP TRIGGER IF EXISTS trg_after_goal_contribution_insert$$
CREATE TRIGGER trg_after_goal_contribution_insert
AFTER INSERT ON goal_contributions
FOR EACH ROW
BEGIN
    DECLARE v_target  DECIMAL(12,2);
    DECLARE v_current DECIMAL(12,2);
    DECLARE v_uid     INT;
    UPDATE goals
    SET    current_amount = current_amount + NEW.amount
    WHERE  goal_id = NEW.goal_id;
    SELECT target_amount, current_amount, user_id
    INTO   v_target, v_current, v_uid
    FROM   goals WHERE goal_id = NEW.goal_id;

    IF v_current >= v_target THEN
        UPDATE goals SET goal_status = 'completed' WHERE goal_id = NEW.goal_id;

        INSERT INTO notifications (user_id, message, notification_type)
        SELECT v_uid,
               CONCAT('🎉 Goal Completed: "', goal_name, '" — ₹', FORMAT(v_target,0), ' achieved!'),
               'goal'
        FROM   goals WHERE goal_id = NEW.goal_id;
    ELSE
        IF ROUND(v_current/v_target*100) IN (50, 75) THEN
            INSERT INTO notifications (user_id, message, notification_type)
            SELECT v_uid,
                   CONCAT('Goal Milestone: "', goal_name, '" reached ',
                          ROUND(v_current/v_target*100), '%!'),
                   'goal'
            FROM   goals WHERE goal_id = NEW.goal_id;
        END IF;
    END IF;
END$$
DROP TRIGGER IF EXISTS trg_before_account_insert$$
CREATE TRIGGER trg_before_account_insert
BEFORE INSERT ON accounts
FOR EACH ROW
BEGIN
    IF NEW.balance < -NEW.overdraft_limit THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Initial balance cannot exceed overdraft limit.';
    END IF;
    IF NEW.opened_on IS NULL THEN
        SET NEW.opened_on = CURDATE();
    END IF;
END$$
DROP TRIGGER IF EXISTS trg_after_loan_payment_insert$$
CREATE TRIGGER trg_after_loan_payment_insert
AFTER INSERT ON loan_payments
FOR EACH ROW
BEGIN
    DECLARE v_uid       INT;
    DECLARE v_remaining DECIMAL(14,2);
    DECLARE v_lname     VARCHAR(100);
    UPDATE loans
    SET    balance_remaining = GREATEST(balance_remaining - NEW.principal_component, 0)
    WHERE  loan_id = NEW.loan_id;

    SELECT balance_remaining, user_id, lender_name
    INTO   v_remaining, v_uid, v_lname
    FROM   loans WHERE loan_id = NEW.loan_id;
    IF v_remaining <= 0 THEN
        UPDATE loans SET status = 'closed' WHERE loan_id = NEW.loan_id;

        INSERT INTO notifications (user_id, message, notification_type)
        VALUES (v_uid,
                CONCAT('🎉 Loan from "', v_lname, '" fully repaid! Outstanding: ₹0'),
                'alert');
    END IF;
END$$
DROP TRIGGER IF EXISTS trg_before_transaction_insert$$
CREATE TRIGGER trg_before_transaction_insert
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE v_kind VARCHAR(20);

    SELECT category_kind INTO v_kind
    FROM   categories WHERE category_id = NEW.category_id;

    IF v_kind = 'income' AND NEW.txn_type = 'debit' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Income category cannot be used for a debit transaction.';
    END IF;
    IF NEW.txn_date IS NULL THEN
        SET NEW.txn_date = NOW();
    END IF;
END$$
DROP TRIGGER IF EXISTS trg_after_bill_status_update$$
CREATE TRIGGER trg_after_bill_status_update
AFTER UPDATE ON bills
FOR EACH ROW
BEGIN
    IF OLD.status <> 'paid' AND NEW.status = 'paid' THEN
        UPDATE reminders
        SET    status = 'dismissed'
        WHERE  linked_bill_id = NEW.bill_id
        AND    status = 'pending';
        INSERT INTO notifications (user_id, message, notification_type)
        VALUES (NEW.user_id,
                CONCAT('Bill "', NEW.bill_name, '" marked as paid ✓'),
                'alert');
        INSERT INTO audit_logs (user_id, table_name, action_name, old_values, new_values, details)
        VALUES (NEW.user_id, 'bills', 'UPDATE',
                JSON_OBJECT('status', OLD.status),
                JSON_OBJECT('status', NEW.status),
                CONCAT('Bill #', NEW.bill_id, ' status: ', OLD.status, ' → ', NEW.status));
    END IF;
END$$

DELIMITER ;