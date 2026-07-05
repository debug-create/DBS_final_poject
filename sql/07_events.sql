USE moneypal_db;
SET GLOBAL event_scheduler = ON;

DELIMITER $$
DROP EVENT IF EXISTS evt_daily_budget_check$$
CREATE EVENT evt_daily_budget_check
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURRENT_DATE, '00:05:00')
DO
BEGIN
    CALL sp_check_budget_alerts();
END$$
DROP EVENT IF EXISTS evt_monthly_summary_refresh$$
CREATE EVENT evt_monthly_summary_refresh
ON SCHEDULE EVERY 1 MONTH
STARTS (DATE_FORMAT(NOW() + INTERVAL 1 MONTH, '%Y-%m-01 01:00:00'))
DO
BEGIN
    CALL sp_generate_monthly_summary(DATE_FORMAT(NOW() - INTERVAL 1 MONTH, '%Y-%m'));
END$$
DROP EVENT IF EXISTS evt_overdue_bills_check$$
CREATE EVENT evt_overdue_bills_check
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURRENT_DATE, '06:00:00')
DO
BEGIN
    UPDATE bills
    SET    status = 'overdue'
    WHERE  status  = 'due'
    AND    due_day < DAY(CURDATE());
    INSERT INTO notifications (user_id, message, notification_type)
    SELECT b.user_id,
           CONCAT('⚠️ Overdue Bill: "', b.bill_name, '" ₹', FORMAT(b.amount, 0)),
           'reminder'
    FROM   bills b
    WHERE  b.status = 'overdue'
    AND    NOT EXISTS (
        SELECT 1 FROM notifications n
        WHERE  n.user_id = b.user_id
        AND    n.message LIKE CONCAT('%', b.bill_name, '%')
        AND    n.notification_type = 'reminder'
        AND    DATE(n.created_at)  = CURDATE()
    );
END$$
DROP EVENT IF EXISTS evt_portfolio_snapshot$$
CREATE EVENT evt_portfolio_snapshot
ON SCHEDULE EVERY 1 WEEK
STARTS (DATE_FORMAT(NOW() + INTERVAL (8 - DAYOFWEEK(NOW())) DAY, '%Y-%m-%d 02:00:00'))
DO
BEGIN
    INSERT INTO investment_portfolio_snapshots
        (user_id, snapshot_date, total_invested, current_value, total_gain_loss, gain_loss_pct)
    SELECT
        ia.user_id,
        CURDATE(),
        SUM(i.units_held * i.avg_price),
        SUM(i.units_held * i.current_price),
        SUM(i.units_held * (i.current_price - i.avg_price)),
        ROUND(SUM(i.units_held * (i.current_price - i.avg_price))
              / NULLIF(SUM(i.units_held * i.avg_price),0) * 100, 2)
    FROM investments i
    JOIN investment_accounts ia ON ia.inv_account_id = i.inv_account_id
    GROUP BY ia.user_id
    ON DUPLICATE KEY UPDATE
        total_invested  = VALUES(total_invested),
        current_value   = VALUES(current_value),
        total_gain_loss = VALUES(total_gain_loss),
        gain_loss_pct   = VALUES(gain_loss_pct);
END$$
DROP EVENT IF EXISTS evt_send_reminder_notifications$$
CREATE EVENT evt_send_reminder_notifications
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURRENT_DATE, '08:00:00')
DO
BEGIN
    INSERT INTO notifications (user_id, message, notification_type)
    SELECT r.user_id,
           CONCAT('📅 Reminder Today: ', r.title),
           'reminder'
    FROM   reminders r
    WHERE  r.status        = 'pending'
    AND    r.reminder_date = CURDATE();

    UPDATE reminders SET status = 'sent' WHERE status = 'pending' AND reminder_date = CURDATE();
    INSERT INTO notifications (user_id, message, notification_type)
    SELECT r.user_id,
           CONCAT('🔔 Reminder Tomorrow: ', r.title),
           'reminder'
    FROM   reminders r
    WHERE  r.status        = 'pending'
    AND    r.reminder_date = DATE_ADD(CURDATE(), INTERVAL 1 DAY)
    AND    NOT EXISTS (
        SELECT 1 FROM notifications n
        WHERE n.user_id = r.user_id
        AND   n.message LIKE CONCAT('%', r.title, '%')
        AND   DATE(n.created_at) = CURDATE()
    );
END$$

DELIMITER ;