
DROP DATABASE IF EXISTS moneypal_db;
CREATE DATABASE moneypal_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE moneypal_db;

SET FOREIGN_KEY_CHECKS = 0;
CREATE TABLE currencies (
    currency_code CHAR(3)     PRIMARY KEY,
    currency_name VARCHAR(50) NOT NULL,
    symbol        VARCHAR(5)  NOT NULL
);
CREATE TABLE app_users (
    user_id       INT           AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    password_hash VARCHAR(64)   NOT NULL,
    role          ENUM('student','admin') NOT NULL DEFAULT 'student',
    is_active     TINYINT(1)    NOT NULL DEFAULT 1,
    created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE user_profiles (
    profile_id             INT           AUTO_INCREMENT PRIMARY KEY,
    user_id                INT           NOT NULL UNIQUE,
    phone                  VARCHAR(15),
    city                   VARCHAR(80),
    monthly_income         DECIMAL(12,2) NOT NULL DEFAULT 0,
    monthly_savings_target DECIMAL(12,2) NOT NULL DEFAULT 0,
    currency_code          CHAR(3)       NOT NULL DEFAULT 'INR',
    date_of_birth          DATE,
    occupation             VARCHAR(100),
    avatar_url             VARCHAR(255),
    created_at             DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)        REFERENCES app_users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (currency_code)  REFERENCES currencies(currency_code)
);
CREATE TABLE user_sessions (
    session_id    INT          AUTO_INCREMENT PRIMARY KEY,
    user_id       INT          NOT NULL,
    session_token VARCHAR(128) NOT NULL UNIQUE,
    ip_address    VARCHAR(45),
    user_agent    VARCHAR(300),
    login_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    logout_at     DATETIME,
    is_active     TINYINT(1)   NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE preferences (
    preference_id         INT         AUTO_INCREMENT PRIMARY KEY,
    user_id               INT         NOT NULL UNIQUE,
    theme                 ENUM('dark','light') NOT NULL DEFAULT 'dark',
    notify_email          TINYINT(1)  NOT NULL DEFAULT 1,
    notify_sms            TINYINT(1)  NOT NULL DEFAULT 0,
    daily_spending_limit  DECIMAL(10,2) NOT NULL DEFAULT 0,
    weekly_report         TINYINT(1)  NOT NULL DEFAULT 1,
    language              VARCHAR(10) NOT NULL DEFAULT 'en',
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE institutions (
    institution_id   INT          AUTO_INCREMENT PRIMARY KEY,
    institution_name VARCHAR(100) NOT NULL,
    institution_type ENUM('bank','wallet','nbfc','cooperative','investment','credit') NOT NULL,
    ifsc_prefix      VARCHAR(10),
    website          VARCHAR(150),
    headquarters     VARCHAR(100),
    is_active        TINYINT(1)   NOT NULL DEFAULT 1
);
CREATE TABLE account_types (
    account_type_id INT          AUTO_INCREMENT PRIMARY KEY,
    type_name       VARCHAR(50)  NOT NULL UNIQUE,
    description     VARCHAR(200)
);
CREATE TABLE accounts (
    account_id           INT           AUTO_INCREMENT PRIMARY KEY,
    user_id              INT           NOT NULL,
    institution_id       INT,
    account_type_id      INT,
    account_name         VARCHAR(100)  NOT NULL,
    account_number_last4 CHAR(4),
    balance              DECIMAL(14,2) NOT NULL DEFAULT 0,
    overdraft_limit      DECIMAL(12,2) NOT NULL DEFAULT 0,
    opened_on            DATE,
    is_active            TINYINT(1)    NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id)          REFERENCES app_users(user_id)       ON DELETE CASCADE,
    FOREIGN KEY (institution_id)   REFERENCES institutions(institution_id),
    FOREIGN KEY (account_type_id)  REFERENCES account_types(account_type_id)
);
CREATE TABLE cards (
    card_id       INT         AUTO_INCREMENT PRIMARY KEY,
    user_id       INT         NOT NULL,
    account_id    INT         NOT NULL,
    card_last4    CHAR(4)     NOT NULL,
    card_type     ENUM('debit','credit','prepaid') NOT NULL,
    card_network  ENUM('visa','mastercard','rupay','amex') NOT NULL DEFAULT 'visa',
    credit_limit  DECIMAL(12,2) NOT NULL DEFAULT 0,
    bill_day      TINYINT     CHECK (bill_day BETWEEN 1 AND 31),
    expiry_month  TINYINT,
    expiry_year   SMALLINT,
    is_active     TINYINT(1)  NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id)    REFERENCES app_users(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE
);
CREATE TABLE card_statements (
    statement_id   INT           AUTO_INCREMENT PRIMARY KEY,
    card_id        INT           NOT NULL,
    statement_month CHAR(7)      NOT NULL,
    due_date       DATE,
    total_due      DECIMAL(12,2) NOT NULL,
    minimum_due    DECIMAL(12,2) NOT NULL,
    status         ENUM('open','paid','overdue') NOT NULL DEFAULT 'open',
    UNIQUE KEY uq_card_stmt (card_id, statement_month),
    FOREIGN KEY (card_id) REFERENCES cards(card_id) ON DELETE CASCADE
);
CREATE TABLE categories (
    category_id   INT         AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE,
    category_kind ENUM('income','expense','transfer','saving') NOT NULL,
    icon          VARCHAR(50),
    color_hex     CHAR(7)
);
CREATE TABLE subcategories (
    subcategory_id   INT         AUTO_INCREMENT PRIMARY KEY,
    category_id      INT         NOT NULL,
    subcategory_name VARCHAR(80) NOT NULL,
    UNIQUE KEY uq_cat_sub (category_id, subcategory_name),
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);
CREATE TABLE payees (
    payee_id   INT         AUTO_INCREMENT PRIMARY KEY,
    payee_name VARCHAR(100) NOT NULL,
    payee_type ENUM('vendor','merchant','individual','landlord','service','government') NOT NULL,
    contact_no VARCHAR(15),
    email      VARCHAR(150),
    gst_number VARCHAR(20)
);
CREATE TABLE merchant_scores (
    merchant_id   INT          AUTO_INCREMENT PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    merchant_city VARCHAR(80),
    category_tag  VARCHAR(50),
    risk_score    TINYINT      NOT NULL DEFAULT 50 CHECK (risk_score BETWEEN 0 AND 100),
    trust_level   ENUM('low','medium','high') NOT NULL DEFAULT 'medium',
    last_updated  DATE
);
CREATE TABLE transactions (
    transaction_id INT            AUTO_INCREMENT PRIMARY KEY,
    user_id        INT            NOT NULL,
    account_id     INT            NOT NULL,
    category_id    INT            NOT NULL,
    subcategory_id INT,
    payee_id       INT,
    merchant_id    INT,
    txn_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    txn_type       ENUM('credit','debit') NOT NULL,
    amount         DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    note           VARCHAR(255),
    payment_mode   ENUM('upi','cash','card','netbanking','cheque','neft','rtgs') NOT NULL DEFAULT 'upi',
    reference_no   VARCHAR(50),
    is_reconciled  TINYINT(1)    NOT NULL DEFAULT 0,
    INDEX idx_user_date (user_id, txn_date),
    INDEX idx_account   (account_id),
    FOREIGN KEY (user_id)        REFERENCES app_users(user_id)       ON DELETE CASCADE,
    FOREIGN KEY (account_id)     REFERENCES accounts(account_id),
    FOREIGN KEY (category_id)    REFERENCES categories(category_id),
    FOREIGN KEY (subcategory_id) REFERENCES subcategories(subcategory_id),
    FOREIGN KEY (payee_id)       REFERENCES payees(payee_id),
    FOREIGN KEY (merchant_id)    REFERENCES merchant_scores(merchant_id)
);
CREATE TABLE transaction_splits (
    split_id       INT           AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT           NOT NULL,
    split_name     VARCHAR(100)  NOT NULL,
    split_amount   DECIMAL(12,2) NOT NULL,
    split_order    TINYINT       NOT NULL DEFAULT 1,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE
);
CREATE TABLE tags (
    tag_id    INT        AUTO_INCREMENT PRIMARY KEY,
    tag_name  VARCHAR(50) NOT NULL UNIQUE,
    color_hex CHAR(7)
);
CREATE TABLE transaction_tags (
    transaction_id INT NOT NULL,
    tag_id         INT NOT NULL,
    PRIMARY KEY (transaction_id, tag_id),
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id)         REFERENCES tags(tag_id)                 ON DELETE CASCADE
);
CREATE TABLE attachments (
    attachment_id  INT          AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT          NOT NULL,
    file_name      VARCHAR(200) NOT NULL,
    file_type      VARCHAR(50),
    file_url       VARCHAR(500),
    file_size_kb   INT          NOT NULL DEFAULT 0,
    uploaded_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE
);
CREATE TABLE budgets (
    budget_id      INT           AUTO_INCREMENT PRIMARY KEY,
    user_id        INT           NOT NULL,
    budget_name    VARCHAR(100)  NOT NULL,
    month_year     CHAR(7)       NOT NULL,
    planned_amount DECIMAL(12,2) NOT NULL,
    created_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_budget (user_id, budget_name, month_year),
    INDEX idx_budget_user_month (user_id, month_year),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE budget_items (
    budget_item_id INT           AUTO_INCREMENT PRIMARY KEY,
    budget_id      INT           NOT NULL,
    category_id    INT           NOT NULL,
    planned_amount DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (budget_id)   REFERENCES budgets(budget_id)     ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE goals (
    goal_id        INT           AUTO_INCREMENT PRIMARY KEY,
    user_id        INT           NOT NULL,
    goal_name      VARCHAR(100)  NOT NULL,
    target_amount  DECIMAL(12,2) NOT NULL,
    current_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    target_date    DATE,
    goal_status    ENUM('active','completed','cancelled','paused') NOT NULL DEFAULT 'active',
    priority       TINYINT       NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 5),
    description    TEXT,
    created_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_goal_user (user_id),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE goal_contributions (
    contribution_id   INT           AUTO_INCREMENT PRIMARY KEY,
    goal_id           INT           NOT NULL,
    transaction_id    INT,
    contribution_date DATE          NOT NULL DEFAULT (CURRENT_DATE),
    amount            DECIMAL(12,2) NOT NULL,
    source_note       VARCHAR(255),
    FOREIGN KEY (goal_id)        REFERENCES goals(goal_id)             ON DELETE CASCADE,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
);
CREATE TABLE recurring_rules (
    rule_id        INT           AUTO_INCREMENT PRIMARY KEY,
    user_id        INT           NOT NULL,
    rule_name      VARCHAR(100)  NOT NULL,
    category_id    INT,
    payee_id       INT,
    amount         DECIMAL(12,2) NOT NULL,
    frequency      ENUM('daily','weekly','monthly','quarterly','yearly') NOT NULL,
    next_run_date  DATE,
    last_run_date  DATE,
    run_count      INT           NOT NULL DEFAULT 0,
    is_active      TINYINT(1)    NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id)     REFERENCES app_users(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (payee_id)    REFERENCES payees(payee_id)
);
CREATE TABLE bills (
    bill_id           INT           AUTO_INCREMENT PRIMARY KEY,
    user_id           INT           NOT NULL,
    bill_name         VARCHAR(100)  NOT NULL,
    due_day           TINYINT       NOT NULL CHECK (due_day BETWEEN 1 AND 31),
    amount            DECIMAL(12,2) NOT NULL,
    status            ENUM('due','paid','overdue','cancelled') NOT NULL DEFAULT 'due',
    auto_pay          TINYINT(1)    NOT NULL DEFAULT 0,
    category_id       INT,
    payee_id          INT,
    recurring_rule_id INT,
    FOREIGN KEY (user_id)           REFERENCES app_users(user_id)     ON DELETE CASCADE,
    FOREIGN KEY (category_id)       REFERENCES categories(category_id),
    FOREIGN KEY (payee_id)          REFERENCES payees(payee_id),
    FOREIGN KEY (recurring_rule_id) REFERENCES recurring_rules(rule_id)
);
CREATE TABLE bill_payments (
    payment_id     INT           AUTO_INCREMENT PRIMARY KEY,
    bill_id        INT           NOT NULL,
    transaction_id INT,
    paid_on        DATE          NOT NULL DEFAULT (CURRENT_DATE),
    amount         DECIMAL(12,2) NOT NULL,
    payment_method ENUM('upi','cash','card','netbanking','cheque') NOT NULL,
    FOREIGN KEY (bill_id)        REFERENCES bills(bill_id)             ON DELETE CASCADE,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
);
CREATE TABLE reminders (
    reminder_id    INT          AUTO_INCREMENT PRIMARY KEY,
    user_id        INT          NOT NULL,
    title          VARCHAR(200) NOT NULL,
    reminder_date  DATE         NOT NULL,
    reminder_time  TIME,
    status         ENUM('pending','sent','dismissed') NOT NULL DEFAULT 'pending',
    linked_bill_id INT,
    FOREIGN KEY (user_id)        REFERENCES app_users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (linked_bill_id) REFERENCES bills(bill_id)
);
CREATE TABLE notifications (
    notification_id   INT      AUTO_INCREMENT PRIMARY KEY,
    user_id           INT      NOT NULL,
    message           TEXT     NOT NULL,
    notification_type ENUM('income','expense','budget','goal','reminder','alert','system') NOT NULL,
    created_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_read           TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE loans (
    loan_id           INT           AUTO_INCREMENT PRIMARY KEY,
    user_id           INT           NOT NULL,
    lender_name       VARCHAR(100)  NOT NULL,
    loan_type         ENUM('education','home','vehicle','personal','gold','business') NOT NULL DEFAULT 'personal',
    principal_amount  DECIMAL(14,2) NOT NULL,
    interest_rate     DECIMAL(5,2)  NOT NULL,
    emi_amount        DECIMAL(10,2) NOT NULL,
    tenure_months     SMALLINT      NOT NULL DEFAULT 12,
    start_date        DATE,
    end_date          DATE,
    balance_remaining DECIMAL(14,2) NOT NULL,
    status            ENUM('active','closed','defaulted') NOT NULL DEFAULT 'active',
    account_id        INT,
    FOREIGN KEY (user_id)    REFERENCES app_users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);
CREATE TABLE loan_payments (
    loan_payment_id     INT           AUTO_INCREMENT PRIMARY KEY,
    loan_id             INT           NOT NULL,
    payment_date        DATE          NOT NULL DEFAULT (CURRENT_DATE),
    amount              DECIMAL(10,2) NOT NULL,
    principal_component DECIMAL(10,2) NOT NULL DEFAULT 0,
    interest_component  DECIMAL(10,2) NOT NULL DEFAULT 0,
    notes               VARCHAR(255),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE
);
CREATE TABLE loan_emi_schedule (
    schedule_id         INT           AUTO_INCREMENT PRIMARY KEY,
    loan_id             INT           NOT NULL,
    emi_number          SMALLINT      NOT NULL,
    due_date            DATE          NOT NULL,
    emi_amount          DECIMAL(10,2) NOT NULL,
    principal_component DECIMAL(10,2) NOT NULL,
    interest_component  DECIMAL(10,2) NOT NULL,
    balance_after       DECIMAL(14,2) NOT NULL,
    status              ENUM('pending','paid','overdue') NOT NULL DEFAULT 'pending',
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE
);
CREATE TABLE investment_accounts (
    inv_account_id INT          AUTO_INCREMENT PRIMARY KEY,
    user_id        INT          NOT NULL,
    platform_name  VARCHAR(100) NOT NULL,
    account_name   VARCHAR(100) NOT NULL,
    risk_profile   ENUM('conservative','moderate','aggressive') NOT NULL DEFAULT 'moderate',
    demat_id       VARCHAR(50),
    pan_number     VARCHAR(10),
    is_active      TINYINT(1)   NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE investments (
    investment_id   INT           AUTO_INCREMENT PRIMARY KEY,
    inv_account_id  INT           NOT NULL,
    investment_name VARCHAR(100)  NOT NULL,
    ticker_symbol   VARCHAR(20),
    asset_class     ENUM('equity','mutual_fund','etf','bond','fd','gold','crypto','real_estate') NOT NULL,
    units_held      DECIMAL(14,4) NOT NULL DEFAULT 0,
    avg_price       DECIMAL(12,4) NOT NULL DEFAULT 0,
    current_price   DECIMAL(12,4) NOT NULL DEFAULT 0,
    last_updated    DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (inv_account_id) REFERENCES investment_accounts(inv_account_id) ON DELETE CASCADE
);
CREATE TABLE investment_transactions (
    inv_tx_id     INT           AUTO_INCREMENT PRIMARY KEY,
    investment_id INT           NOT NULL,
    txn_date      DATE          NOT NULL DEFAULT (CURRENT_DATE),
    txn_type      ENUM('buy','sell','dividend','split','bonus') NOT NULL,
    units         DECIMAL(14,4),
    unit_price    DECIMAL(12,4),
    amount        DECIMAL(12,2) NOT NULL,
    charges       DECIMAL(10,2) NOT NULL DEFAULT 0,
    notes         VARCHAR(255),
    FOREIGN KEY (investment_id) REFERENCES investments(investment_id) ON DELETE CASCADE
);
CREATE TABLE investment_portfolio_snapshots (
    snapshot_id     INT           AUTO_INCREMENT PRIMARY KEY,
    user_id         INT           NOT NULL,
    snapshot_date   DATE          NOT NULL,
    total_invested  DECIMAL(14,2) NOT NULL DEFAULT 0,
    current_value   DECIMAL(14,2) NOT NULL DEFAULT 0,
    total_gain_loss DECIMAL(14,2) NOT NULL DEFAULT 0,
    gain_loss_pct   DECIMAL(6,2)  NOT NULL DEFAULT 0,
    UNIQUE KEY uq_snapshot (user_id, snapshot_date),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE exchange_rates (
    rate_id            INT           AUTO_INCREMENT PRIMARY KEY,
    base_currency_code CHAR(3)       NOT NULL,
    quote_currency_code CHAR(3)      NOT NULL,
    rate_value         DECIMAL(12,6) NOT NULL,
    rate_date          DATE          NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (base_currency_code)  REFERENCES currencies(currency_code),
    FOREIGN KEY (quote_currency_code) REFERENCES currencies(currency_code)
);
CREATE TABLE monthly_summaries (
    summary_id     INT           AUTO_INCREMENT PRIMARY KEY,
    user_id        INT           NOT NULL,
    month_year     CHAR(7)       NOT NULL,
    total_income   DECIMAL(14,2) NOT NULL DEFAULT 0,
    total_expense  DECIMAL(14,2) NOT NULL DEFAULT 0,
    net_savings    DECIMAL(14,2) NOT NULL DEFAULT 0,
    savings_rate   DECIMAL(5,2)  NOT NULL DEFAULT 0,
    notes          TEXT,
    generated_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_summary (user_id, month_year),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE cashflow_forecasts (
    forecast_id       INT           AUTO_INCREMENT PRIMARY KEY,
    user_id           INT           NOT NULL,
    forecast_month    CHAR(7)       NOT NULL,
    expected_income   DECIMAL(14,2) NOT NULL,
    expected_expense  DECIMAL(14,2) NOT NULL,
    confidence_score  DECIMAL(5,2)  NOT NULL DEFAULT 75,
    created_at        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE audit_logs (
    log_id      INT          AUTO_INCREMENT PRIMARY KEY,
    user_id     INT,
    table_name  VARCHAR(80)  NOT NULL,
    action_name ENUM('INSERT','UPDATE','DELETE','LOGIN','LOGOUT','SEED') NOT NULL,
    action_ts   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    old_values  JSON,
    new_values  JSON,
    details     TEXT,
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE SET NULL
);
CREATE TABLE financial_reports (
    report_id     INT          AUTO_INCREMENT PRIMARY KEY,
    user_id       INT          NOT NULL,
    report_type   ENUM('monthly','quarterly','annual','custom') NOT NULL,
    report_period VARCHAR(20)  NOT NULL,
    generated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_data   JSON,
    file_url      VARCHAR(500),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE insurance_policies (
    policy_id          INT           AUTO_INCREMENT PRIMARY KEY,
    user_id            INT           NOT NULL,
    policy_name        VARCHAR(100)  NOT NULL,
    insurance_type     ENUM('health','life','vehicle','property','travel') NOT NULL,
    provider_name      VARCHAR(100)  NOT NULL,
    policy_number      VARCHAR(50)   NOT NULL,
    premium_amount     DECIMAL(10,2) NOT NULL,
    premium_frequency  ENUM('monthly','quarterly','yearly') NOT NULL,
    coverage_amount    DECIMAL(14,2) NOT NULL,
    start_date         DATE          NOT NULL,
    end_date           DATE,
    status             ENUM('active','lapsed','claimed','cancelled') NOT NULL DEFAULT 'active',
    nominee_name       VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);
CREATE TABLE insurance_premiums (
    premium_id     INT           AUTO_INCREMENT PRIMARY KEY,
    policy_id      INT           NOT NULL,
    due_date       DATE          NOT NULL,
    paid_date      DATE,
    amount         DECIMAL(10,2) NOT NULL,
    status         ENUM('pending','paid','overdue') NOT NULL DEFAULT 'pending',
    transaction_id INT,
    FOREIGN KEY (policy_id)      REFERENCES insurance_policies(policy_id) ON DELETE CASCADE,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
);
CREATE TABLE tax_records (
    tax_id           INT           AUTO_INCREMENT PRIMARY KEY,
    user_id          INT           NOT NULL,
    financial_year   CHAR(9)       NOT NULL,
    total_income     DECIMAL(14,2) NOT NULL DEFAULT 0,
    total_deductions DECIMAL(14,2) NOT NULL DEFAULT 0,
    taxable_income   DECIMAL(14,2) NOT NULL DEFAULT 0,
    tax_paid         DECIMAL(12,2) NOT NULL DEFAULT 0,
    tax_refund       DECIMAL(12,2) NOT NULL DEFAULT 0,
    itr_filed        TINYINT(1)    NOT NULL DEFAULT 0,
    itr_filed_date   DATE,
    regime           ENUM('old','new') NOT NULL DEFAULT 'new',
    notes            TEXT,
    UNIQUE KEY uq_tax (user_id, financial_year),
    FOREIGN KEY (user_id) REFERENCES app_users(user_id) ON DELETE CASCADE
);

SET FOREIGN_KEY_CHECKS = 1;
CREATE INDEX idx_txn_category    ON transactions(category_id);
CREATE INDEX idx_txn_txn_type    ON transactions(txn_type);
CREATE INDEX idx_bill_status     ON bills(user_id, status);
CREATE INDEX idx_goal_status     ON goals(user_id, goal_status);
CREATE INDEX idx_loans_status    ON loans(user_id, status);
CREATE INDEX idx_notif_unread    ON notifications(user_id, is_read);
CREATE INDEX idx_audit_ts        ON audit_logs(action_ts);
CREATE INDEX idx_inv_tx_date     ON investment_transactions(txn_date);
CREATE INDEX idx_loan_sched_due  ON loan_emi_schedule(loan_id, status, due_date);