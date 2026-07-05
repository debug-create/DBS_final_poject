# MoneyPal - Premium Finance Dashboard

A comprehensive personal finance management system built with Python, Streamlit, and MySQL. MoneyPal provides a complete solution for tracking income, expenses, budgets, investments, loans, insurance, and financial goals with an intuitive web interface.

## 🌟 Features

### Core Functionality
- **Dashboard**: Real-time overview of net worth, monthly income/expenses, active goals, and pending bills
- **Transaction Management**: Log and categorize income/expenses with multiple payment modes
- **Budget Tracking**: Set monthly budgets by category and monitor spending vs. planned amounts
- **Goal Tracking**: Create savings goals with target amounts and track progress over time
- **Bill Management**: Manage recurring bills with due date tracking and payment reminders
- **Loan & EMI Tracking**: Monitor loans with EMI schedules and payment history
- **Investment Portfolio**: Track investments across multiple platforms with P&L analysis
- **Insurance Management**: Manage insurance policies and premium schedules
- **Financial Reports**: Generate monthly summaries and analyze spending trends
- **Database Info**: View complete database schema and statistics

### Advanced Features
- **Automated Alerts**: Budget alerts, bill reminders, and goal milestone notifications
- **Audit Trail**: Complete logging of all financial activities
- **Multi-Currency Support**: Handle transactions in multiple currencies
- **Merchant Risk Scoring**: Track merchant trust levels and spending patterns
- **Scheduled Events**: Automated daily/monthly tasks for budget checks and summaries
- **Complex Analytics**: Window functions, rolling averages, and trend analysis

## 🏗️ Architecture

### Technology Stack
- **Frontend**: Streamlit (Python web framework)
- **Backend**: Python 3.x
- **Database**: MySQL 8.0+
- **ORM**: PyMySQL for database connectivity
- **Data Processing**: Pandas for data manipulation
- **Configuration**: python-dotenv for environment management

### Database Schema
The database consists of **43 tables** organized into the following categories:

#### User Management
- `app_users` - User accounts with authentication
- `user_profiles` - User profile information
- `user_sessions` - Session management
- `preferences` - User preferences and settings

#### Financial Accounts
- `institutions` - Banks, wallets, investment platforms
- `account_types` - Account type definitions
- `accounts` - User financial accounts
- `cards` - Debit/credit card details
- `card_statements` - Monthly card statements

#### Transactions
- `transactions` - Core transaction records
- `transaction_splits` - Split transaction details
- `transaction_tags` - Transaction categorization
- `attachments` - Receipt and document attachments
- `categories` - Income/expense categories
- `subcategories` - Detailed category breakdown
- `payees` - Merchant and payee information
- `merchant_scores` - Merchant risk assessment

#### Budgeting & Goals
- `budgets` - Monthly budget definitions
- `budget_items` - Budget category allocations
- `goals` - Savings goals
- `goal_contributions` - Goal funding history

#### Bills & Recurring
- `recurring_rules` - Recurring transaction rules
- `bills` - Bill tracking
- `bill_payments` - Payment history
- `reminders` - Reminder system
- `notifications` - User notifications

#### Loans
- `loans` - Loan details
- `loan_payments` - Payment history
- `loan_emi_schedule` - EMI schedule

#### Investments
- `investment_accounts` - Investment platform accounts
- `investments` - Individual holdings
- `investment_transactions` - Buy/sell transactions
- `investment_portfolio_snapshots` - Portfolio value history

#### Insurance
- `insurance_policies` - Policy details
- `insurance_premiums` - Premium schedule

#### Reporting & Analysis
- `monthly_summaries` - Monthly financial summaries
- `cashflow_forecasts` - Cash flow predictions
- `audit_logs` - Complete audit trail
- `financial_reports` - Generated reports
- `tax_records` - Tax planning information

#### System
- `currencies` - Currency definitions
- `exchange_rates` - Currency exchange rates
- `tags` - Transaction tags

### Database Objects

#### Views (10)
- `v_recent_transactions` - Recent transactions with joined data
- `v_budget_progress` - Budget utilization tracking
- `v_goal_progress` - Goal completion status
- `v_dashboard_summary` - Dashboard KPIs
- `v_loan_summary` - Loan overview
- `v_investment_summary` - Portfolio summary
- `v_category_spend` - Category-wise spending
- `v_upcoming_bills` - Bill due date calculations
- `v_monthly_trend` - Monthly income/expense trends
- `v_insurance_overview` - Policy summary

#### Functions (6)
- `fn_get_user_balance` - Calculate total user balance
- `fn_get_monthly_savings_rate` - Calculate savings rate percentage
- `fn_get_goal_progress_pct` - Calculate goal completion percentage
- `fn_calculate_emi` - Calculate loan EMI using standard formula
- `fn_get_budget_utilization` - Calculate budget utilization percentage
- `fn_get_net_worth` - Calculate comprehensive net worth

#### Stored Procedures (6)
- `sp_add_transaction` - Add transaction with validation and audit
- `sp_generate_monthly_summary` - Generate monthly financial summaries
- `sp_check_budget_alerts` - Check and send budget alerts
- `sp_generate_emi_schedule` - Generate complete EMI schedule
- `sp_mark_bill_paid` - Mark bills as paid with transaction creation
- `sp_contribution_report` - Generate goal contribution reports

#### Triggers (8)
- `trg_after_transaction_insert` - Audit logging and notifications
- `trg_after_transaction_update` - Balance updates on modification
- `trg_after_transaction_delete` - Balance restoration on deletion
- `trg_after_goal_contribution_insert` - Goal progress updates
- `trg_before_account_insert` - Account validation
- `trg_after_loan_payment_insert` - Loan balance updates
- `trg_before_transaction_insert` - Transaction validation
- `trg_after_bill_status_update` - Bill payment notifications

#### Events (5)
- `evt_daily_budget_check` - Daily budget utilization check
- `evt_monthly_summary_refresh` - Monthly summary generation
- `evt_overdue_bills_check` - Overdue bill detection
- `evt_portfolio_snapshot` - Weekly portfolio value snapshot
- `evt_send_reminder_notifications` - Daily reminder notifications

## 📁 Project Structure

```
DBS_final_project-main/
├── .env                    # Environment configuration
├── app.py                  # Main Streamlit application
├── requirements.txt        # Python dependencies
├── setup_db.py            # Database setup script
├── verify_db.py           # Database verification script
└── sql/                   # SQL schema and data files
    ├── 01_schema.sql      # Database schema (43 tables)
    ├── 02_seed_data.sql   # Sample data for testing
    ├── 03_views.sql       # Database views (10)
    ├── 04_functions.sql   # Custom functions (6)
    ├── 05_procedures.sql  # Stored procedures (6)
    ├── 06_triggers.sql    # Database triggers (8)
    ├── 07_events.sql      # Scheduled events (5)
    └── 08_complex_queries.sql # Advanced SQL queries (12)
```

## 🚀 Installation & Setup

### Prerequisites
- Python 3.8 or higher
- MySQL 8.0 or higher
- pip (Python package manager)

### Step 1: Clone the Repository
```bash
git clone https://github.com/debug-create/DBS_final_poject.git
cd DBS_final_poject-main
```

### Step 2: Install Python Dependencies
```bash
pip install -r requirements.txt
```

### Step 3: Configure Environment
Create a `.env` file in the project root with the following configuration:

```env
APP_TITLE=MoneyPal
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=moneypal_db
DB_USER=root
DB_PASS=your_mysql_password
```

### Step 4: Setup Database
Run the database setup script to create the schema and populate sample data:

```bash
python setup_db.py
```

This will execute all SQL files in order:
1. Create database schema (43 tables)
2. Insert seed data (sample users, transactions, etc.)
3. Create views (10)
4. Create functions (6)
5. Create stored procedures (6)
6. Create triggers (8)
7. Create scheduled events (5)

### Step 5: Verify Installation
Run the verification script to ensure all database objects are created correctly:

```bash
python verify_db.py
```

Expected output:
```
✅ Tables:    43/43
✅ Views:     10/10
✅ Functions: 6/6
✅ Triggers:  8/8
✅ Events:    5/5
✅ Q1-Q12:    ALL PASSED
```

### Step 6: Run the Application
```bash
streamlit run app.py
```

The application will be available at `http://localhost:8501`

## 🔐 Default Credentials

The seed data includes the following test accounts:

| Email | Password | Role | Name |
|-------|----------|------|------|
| demo@moneypal.edu | demo123 | student | Chirag Mishra |
| priya@moneypal.edu | priya123 | student | Priya Sharma |
| admin@moneypal.edu | admin123 | admin | Admin User |

## 📊 Application Pages

### 1. Dashboard
- Personalized greeting based on time of day
- Net worth calculation (assets - liabilities)
- KPI cards: Total Balance, Monthly Income, Monthly Spend, Active Goals, Pending Bills
- Recent transactions table
- Goal progress visualization

### 2. Transactions
- Add new transactions with category and payment mode
- View recent transactions with filtering
- Transaction type indicators (credit/debit)
- Integration with `sp_add_transaction` stored procedure

### 3. Budgets
- View budget utilization by category
- Progress bars showing spending vs. planned
- Create new budgets with category allocation
- Integration with `fn_get_budget_utilization` function

### 4. Goals
- Track savings goals with progress percentages
- Add contributions to goals
- Priority-based goal ordering
- Automatic status updates on completion

### 5. Bills
- View due and paid bills
- Mark bills as paid with transaction creation
- Integration with `sp_mark_bill_paid` stored procedure
- Automatic reminder notifications

### 6. Loans & EMI
- View active loans with repayment progress
- EMI calculator using `fn_calculate_emi` function
- Generate EMI schedules with `sp_generate_emi_schedule`
- Track principal vs. interest components

### 7. Investments
- Portfolio overview across multiple platforms
- Individual holdings with P&L analysis
- Asset class breakdown
- Current market value vs. cost basis

### 8. Insurance
- View active insurance policies
- Track premium schedules
- Coverage amount and policy details
- Premium payment status

### 9. Reports
- Monthly income/expense trends
- Month-over-month comparisons using LAG window functions
- Top spending categories
- Audit log viewing
- Integration with `sp_generate_monthly_summary`

### 10. DB Info
- Database statistics (tables, views, routines, triggers, events)
- Table row counts
- Stored routine listing
- Trigger information

## 🔧 Advanced SQL Features

The project demonstrates advanced MySQL capabilities:

### Window Functions
- Rolling 3-month averages for category spending
- Month-over-month comparisons with LAG()
- Cumulative interest and principal calculations
- Running totals and rankings

### Complex Joins
- Multi-table joins for transaction enrichment
- Self-joins for trend analysis
- OUTER JOINs for comprehensive reporting

### Recursive CTEs
- EMI schedule generation with recursive balance calculations

### JSON Operations
- Audit log storage using JSON data type
- Report data serialization

### Stored Programs
- Transactional integrity with procedures
- Business logic encapsulation in functions
- Automated data validation with triggers

### Event Scheduling
- Automated daily budget checks
- Monthly summary generation
- Portfolio value snapshots

## 🎨 UI Features

- **Dark/Light Theme**: Customizable theme support
- **Responsive Design**: Works on desktop and mobile
- **Animated Components**: Smooth transitions and animations
- **Color-coded Indicators**: Visual status indicators (green for positive, red for negative)
- **Custom Tables**: Styled data tables with formatting
- **KPI Cards**: Key performance indicators with progress indicators
- **Badge System**: Status badges for transactions, goals, and bills

## 📈 Sample Data

The seed data includes:
- 3 users with different roles
- 9 accounts across various institutions
- 25+ transactions spanning multiple months
- 6 budgets with category allocations
- 6 savings goals with contributions
- 5 bills with payment history
- 2 loans with EMI schedules
- 8 investment holdings
- 4 insurance policies
- Complete audit trail

## 🔍 Database Verification

The `verify_db.py` script checks:
- Table count (expected: 43)
- View count (expected: 10)
- Function count (expected: 6)
- Trigger count (expected: 8)
- Event count (expected: 5)
- Complex query execution (12 queries)

## 🛠️ Development

### Adding New Features

1. **Database Changes**: Modify SQL files in the `sql/` directory
2. **Application Logic**: Update `app.py` with new pages or functionality
3. **Dependencies**: Add new packages to `requirements.txt`

### Database Modifications

To modify the database schema:
1. Update the appropriate SQL file in `sql/`
2. Run `python setup_db.py` to apply changes
3. Run `python verify_db.py` to verify integrity

### Adding New Pages

1. Create a new function in `app.py` following the existing pattern
2. Add the page name to the `NAV_PAGES` list
3. Add an icon to the `NAV_ICONS` dictionary
4. Add routing logic in the main page dispatcher

## 📝 License

This project is created for educational purposes as a Database Systems final project.

## 👥 Authors

- Chirag Mishra
- Database Systems Course Project

## 🙏 Acknowledgments

- Streamlit for the amazing web framework
- MySQL for the robust database system
- The open-source community for excellent libraries

---

**Note**: This project demonstrates comprehensive database design principles including normalization, indexing, constraints, stored procedures, triggers, and advanced SQL features. It serves as a complete reference for building production-grade financial applications.
