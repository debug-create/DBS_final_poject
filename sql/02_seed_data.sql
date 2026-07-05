USE moneypal_db;
INSERT INTO currencies VALUES
  ('INR','Indian Rupee','₹'),
  ('USD','US Dollar','$'),
  ('EUR','Euro','€'),
  ('GBP','British Pound','£'),
  ('JPY','Japanese Yen','¥');
INSERT INTO institutions (institution_name,institution_type,ifsc_prefix,website,headquarters) VALUES
  ('HDFC Bank','bank','HDFC','https://hdfcbank.com','Mumbai'),
  ('State Bank of India','bank','SBIN','https://sbi.co.in','Mumbai'),
  ('ICICI Bank','bank','ICIC','https://icicibank.com','Mumbai'),
  ('Axis Bank','bank','UTIB','https://axisbank.com','Mumbai'),
  ('Paytm Wallet','wallet',NULL,'https://paytm.com','Noida'),
  ('PhonePe Wallet','wallet',NULL,'https://phonepe.com','Bengaluru'),
  ('Groww','investment',NULL,'https://groww.in','Bengaluru'),
  ('Zerodha','investment',NULL,'https://zerodha.com','Bengaluru'),
  ('LIC','investment',NULL,'https://licindia.in','Mumbai'),
  ('Cred','credit',NULL,'https://cred.club','Bengaluru');
INSERT INTO account_types (type_name,description) VALUES
  ('Savings','Regular savings account'),
  ('Current','Current/business account'),
  ('Cash','Physical cash wallet'),
  ('Credit Card','Credit card account'),
  ('Investment','Investment/demat account'),
  ('Fixed Deposit','Fixed deposit account'),
  ('Recurring Deposit','Recurring deposit');
INSERT INTO app_users (full_name,email,password_hash,role) VALUES
  ('Chirag Mishra',  'demo@moneypal.edu',  SHA2('demo123',256), 'student'),
  ('Priya Sharma',   'priya@moneypal.edu', SHA2('priya123',256),'student'),
  ('Admin User',     'admin@moneypal.edu', SHA2('admin123',256),'admin');
INSERT INTO user_profiles (user_id,phone,city,monthly_income,monthly_savings_target,currency_code,date_of_birth,occupation) VALUES
  (1,'9876543210','Manipal',45000,12000,'INR','2002-05-14','Student'),
  (2,'9845123456','Udupi',38000,10000,'INR','2001-11-22','Student'),
  (3,'9123456789','Bangalore',120000,40000,'INR','1990-03-08','Professional');
INSERT INTO preferences (user_id,theme,notify_email,notify_sms,daily_spending_limit,weekly_report) VALUES
  (1,'dark',1,0,2500,1),
  (2,'light',1,1,2000,1),
  (3,'dark',1,0,5000,1);
INSERT INTO user_sessions (user_id,session_token,ip_address,login_at) VALUES
  (1,SHA2(CONCAT('sess',NOW()),256),'192.168.1.10',NOW()),
  (2,SHA2(CONCAT('sess2',NOW()),256),'192.168.1.20',NOW());
INSERT INTO accounts (user_id,institution_id,account_type_id,account_name,account_number_last4,balance,opened_on) VALUES
  (1,1,1,'HDFC Savings','1234',56000,'2021-07-15'),
  (1,2,2,'SBI Current','7788',14200,'2020-01-10'),
  (1,5,3,'Paytm Wallet','0001',2450,'2022-03-05'),
  (1,10,4,'Cred Card','9900',-3200,'2023-01-01'),
  (1,7,5,'Groww Portfolio','4444',18000,'2022-06-01'),
  (2,3,1,'ICICI Savings','4321',35000,'2020-09-10'),
  (2,4,1,'Axis Bank','9012',8500,'2021-11-20'),
  (3,1,1,'HDFC Premium','5678',250000,'2015-04-01'),
  (3,8,5,'Zerodha DEMAT','3344',500000,'2018-10-10');
INSERT INTO cards (user_id,account_id,card_last4,card_type,card_network,credit_limit,bill_day,expiry_month,expiry_year) VALUES
  (1,1,'8844','debit','visa',0,NULL,6,2027),
  (1,4,'2211','credit','mastercard',50000,10,9,2026),
  (2,6,'7711','debit','rupay',0,NULL,12,2028),
  (3,8,'3399','credit','visa',200000,15,3,2025);
INSERT INTO card_statements (card_id,statement_month,due_date,total_due,minimum_due,status) VALUES
  (2, DATE_FORMAT(NOW(),'%Y-%m'), DATE_ADD(CURDATE(),INTERVAL 12 DAY), 7600, 760, 'open'),
  (2, DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 1 MONTH),'%Y-%m'), DATE_ADD(CURDATE(),INTERVAL -18 DAY), 4200, 420, 'paid'),
  (4, DATE_FORMAT(NOW(),'%Y-%m'), DATE_ADD(CURDATE(),INTERVAL 10 DAY), 18500, 1850, 'open');
INSERT INTO categories (category_name,category_kind,icon,color_hex) VALUES
  ('Salary','income','💼','#3ecf8e'),
  ('Freelance','income','💻','#5b6cf9'),
  ('Business Income','income','🏢','#06b6d4'),
  ('Interest','income','🏦','#f59e0b'),
  ('Rent Received','income','🏠','#10b981'),
  ('Rent','expense','🏘','#f06a6a'),
  ('Food','expense','🍔','#f97316'),
  ('Travel','expense','✈','#8b5cf6'),
  ('Study','expense','📚','#3b82f6'),
  ('Shopping','expense','🛍','#ec4899'),
  ('Healthcare','expense','💊','#ef4444'),
  ('Utilities','expense','💡','#f59e0b'),
  ('Entertainment','expense','🎬','#a855f7'),
  ('Insurance','expense','🛡','#6366f1'),
  ('Gym & Fitness','expense','💪','#14b8a6'),
  ('Savings','saving','💰','#22c55e'),
  ('Investment','saving','📈','#06b6d4'),
  ('Transfer','transfer','🔄','#94a3b8'),
  ('Loan Repayment','expense','💳','#dc2626'),
  ('Miscellaneous','expense','📦','#6b7280');
INSERT INTO subcategories (category_id,subcategory_name) VALUES
  (1,'Monthly Salary'),(1,'Bonus'),(1,'Increment'),(1,'Arrears'),
  (2,'Tutoring'),(2,'Design Work'),(2,'Writing'),(2,'Consulting'),
  (3,'Product Sales'),(3,'Commission'),
  (4,'Savings Interest'),(4,'FD Interest'),(4,'Dividend'),
  (5,'Flat Rent'),(5,'Commercial Rent'),
  (6,'Hostel Fee'),(6,'Room Rent'),(6,'Paying Guest'),
  (7,'Mess'),(7,'Cafe'),(7,'Groceries'),(7,'Swiggy/Zomato'),(7,'Street Food'),
  (8,'Bus'),(8,'Rail'),(8,'Cab'),(8,'Flight'),(8,'Metro'),
  (9,'Books'),(9,'Courses'),(9,'Stationery'),(9,'Online Subscription'),
  (10,'Clothes'),(10,'Electronics'),(10,'Accessories'),(10,'Household'),
  (11,'Medicine'),(11,'Consultation'),(11,'Lab Tests'),(11,'Hospital'),
  (12,'Electricity'),(12,'Water'),(12,'Internet'),(12,'Gas'),
  (13,'Movies'),(13,'Gaming'),(13,'Streaming'),(13,'Events'),
  (14,'Health Insurance'),(14,'Life Insurance'),(14,'Vehicle Insurance'),
  (15,'Gym Membership'),(15,'Supplements'),
  (16,'Emergency Fund'),(16,'Goal Savings'),(16,'Fixed Deposit'),
  (17,'Mutual Fund'),(17,'Stocks'),(17,'ETF'),(17,'Crypto'),
  (18,'Bank Transfer'),(18,'Wallet Transfer'),
  (19,'Home Loan EMI'),(19,'Education Loan EMI'),(19,'Car Loan EMI'),
  (20,'Other');
INSERT INTO payees (payee_name,payee_type,contact_no,email) VALUES
  ('MIT Mess','vendor','9000000001','mess@mit.edu'),
  ('Amazon India','merchant',NULL,'cs@amazon.in'),
  ('College Canteen','vendor','9000000002',NULL),
  ('Uber India','service',NULL,'support@uber.com'),
  ('Manipal Hostel Office','landlord','9000000003','hostel@manipal.edu'),
  ('Bookstore Campus','merchant','9000000004',NULL),
  ('Netflix India','service',NULL,'help@netflix.com'),
  ('Spotify','service',NULL,'support@spotify.com'),
  ('Apollo Pharmacy','merchant','9000000005','info@apollo.com'),
  ('KSRTC','service',NULL,NULL),
  ('Indian Railways','service',NULL,NULL),
  ('Electricity Board','government','1800000001',NULL),
  ('Internet Provider','service','1800000002',NULL),
  ('College Fee Office','government','9000000006','fees@manipal.edu'),
  ('Swiggy','service',NULL,'support@swiggy.com'),
  ('Zomato','merchant',NULL,'support@zomato.com'),
  ('Reliance Digital','merchant',NULL,'cs@reliancedigital.in'),
  ('D-Mart','merchant',NULL,NULL),
  ('Decathlon','merchant',NULL,'support@decathlon.in'),
  ('Airtel','service',NULL,'care@airtel.com');
INSERT INTO merchant_scores (merchant_name,merchant_city,category_tag,risk_score,trust_level,last_updated) VALUES
  ('Amazon India','Bengaluru','ecommerce',20,'high',CURDATE()),
  ('Swiggy','Bengaluru','food_delivery',25,'high',CURDATE()),
  ('Zomato','Mumbai','food_delivery',30,'high',CURDATE()),
  ('Reliance Digital','Mumbai','electronics',20,'high',CURDATE()),
  ('Apollo Pharmacy','Manipal','healthcare',15,'high',CURDATE()),
  ('D-Mart','Udupi','grocery',10,'high',CURDATE()),
  ('Uber India','Bengaluru','transport',35,'medium',CURDATE()),
  ('Netflix India','Mumbai','streaming',15,'high',CURDATE()),
  ('Spotify','Mumbai','streaming',15,'high',CURDATE()),
  ('Unknown Vendor','Manipal','misc',70,'low',CURDATE());
INSERT INTO tags (tag_name,color_hex) VALUES
  ('essentials','#22c55e'),
  ('academic','#3b82f6'),
  ('travel','#8b5cf6'),
  ('online','#06b6d4'),
  ('monthly','#f59e0b'),
  ('one-time','#ec4899'),
  ('reimbursable','#10b981'),
  ('tax-deductible','#f97316');
INSERT INTO transactions (user_id,account_id,category_id,subcategory_id,payee_id,merchant_id,txn_date,txn_type,amount,note,payment_mode,reference_no,is_reconciled) VALUES
(1,2,1,1,NULL,NULL,DATE_SUB(NOW(),INTERVAL 65 DAY),'credit',45000,'Monthly salary','netbanking','SAL-001',1),
(1,1,2,5,NULL,NULL,DATE_SUB(NOW(),INTERVAL 60 DAY),'credit',8000,'Tutoring fee - John','upi','FREE-001',1),
(1,1,7,19,1,2,DATE_SUB(NOW(),INTERVAL 63 DAY),'debit',2200,'Mess fee March','upi','MESS-001',1),
(1,3,8,26,10,NULL,DATE_SUB(NOW(),INTERVAL 62 DAY),'debit',350,'Bus to Udupi','cash','BUS-001',1),
(1,1,9,31,6,1,DATE_SUB(NOW(),INTERVAL 61 DAY),'debit',1200,'Data structures book','upi','BOOK-001',1),
(1,1,10,33,2,1,DATE_SUB(NOW(),INTERVAL 59 DAY),'debit',3500,'Shoes - Amazon','card','AMZ-001',1),
(1,1,6,17,5,NULL,DATE_SUB(NOW(),INTERVAL 58 DAY),'debit',12000,'Hostel fee','upi','HOST-001',1),
(1,1,11,41,9,5,DATE_SUB(NOW(),INTERVAL 57 DAY),'debit',650,'Medicine','upi','MED-001',1),
(1,1,16,47,NULL,NULL,DATE_SUB(NOW(),INTERVAL 55 DAY),'debit',3000,'Emergency fund saving','upi','SAV-001',1),
(1,1,13,53,7,8,DATE_SUB(NOW(),INTERVAL 53 DAY),'debit',499,'Netflix subscription','card','NET-001',1),
(1,2,1,1,NULL,NULL,DATE_SUB(NOW(),INTERVAL 35 DAY),'credit',45000,'Monthly salary','netbanking','SAL-002',1),
(1,1,2,6,NULL,NULL,DATE_SUB(NOW(),INTERVAL 30 DAY),'credit',5500,'Design project payment','upi','FREE-002',1),
(1,1,4,12,NULL,NULL,DATE_SUB(NOW(),INTERVAL 28 DAY),'credit',320,'SBI interest','netbanking','INT-001',1),
(1,1,7,20,3,3,DATE_SUB(NOW(),INTERVAL 33 DAY),'debit',180,'Canteen lunch','cash','CANT-001',1),
(1,3,7,21,18,6,DATE_SUB(NOW(),INTERVAL 32 DAY),'debit',850,'Groceries D-Mart','upi','GROC-001',1),
(1,1,8,28,4,7,DATE_SUB(NOW(),INTERVAL 29 DAY),'debit',320,'Uber to station','upi','UBER-001',1),
(1,1,9,34,7,8,DATE_SUB(NOW(),INTERVAL 27 DAY),'debit',299,'Coursera month','card','CORS-001',1),
(1,1,6,17,5,NULL,DATE_SUB(NOW(),INTERVAL 26 DAY),'debit',12000,'Hostel fee','upi','HOST-002',1),
(1,1,7,24,15,2,DATE_SUB(NOW(),INTERVAL 25 DAY),'debit',420,'Swiggy dinner','upi','SWIG-001',1),
(1,1,12,44,20,NULL,DATE_SUB(NOW(),INTERVAL 24 DAY),'debit',799,'Airtel recharge','upi','AIR-001',1),
(1,1,16,47,NULL,NULL,DATE_SUB(NOW(),INTERVAL 23 DAY),'debit',4000,'Goal savings','upi','SAV-002',1),
(1,1,19,59,14,NULL,DATE_SUB(NOW(),INTERVAL 22 DAY),'debit',6200,'Education loan EMI','netbanking','EMI-001',1),
(1,1,11,43,9,5,DATE_SUB(NOW(),INTERVAL 20 DAY),'debit',1200,'Lab tests','upi','LAB-001',1),
(1,4,10,34,17,4,DATE_SUB(NOW(),INTERVAL 18 DAY),'debit',7500,'Headphones Reliance','card','REL-001',1),
(1,2,1,1,NULL,NULL,DATE_SUB(NOW(),INTERVAL 5 DAY),'credit',45000,'Monthly salary','netbanking','SAL-003',0),
(1,1,2,7,NULL,NULL,DATE_SUB(NOW(),INTERVAL 3 DAY),'credit',3000,'Article writing','upi','FREE-003',0),
(1,1,7,19,1,2,DATE_SUB(NOW(),INTERVAL 4 DAY),'debit',2200,'Mess fee','upi','MESS-003',0),
(1,3,8,27,4,7,DATE_SUB(NOW(),INTERVAL 4 DAY),'debit',280,'Auto to college','cash','AUTO-001',0),
(1,1,9,31,6,1,DATE_SUB(NOW(),INTERVAL 3 DAY),'debit',580,'Notebook & pens','upi','STAT-001',0),
(1,1,13,53,7,8,DATE_SUB(NOW(),INTERVAL 2 DAY),'debit',499,'Netflix month','card','NET-003',0),
(1,1,7,24,15,2,DATE_SUB(NOW(),INTERVAL 2 DAY),'debit',350,'Swiggy lunch','upi','SWIG-002',0),
(1,4,10,33,2,1,DATE_SUB(NOW(),INTERVAL 1 DAY),'debit',1299,'T-shirt Amazon','card','AMZ-002',0),
(1,1,15,56,19,NULL,CURDATE(),'debit',1200,'Gym membership','upi','GYM-001',0),
(1,1,16,47,NULL,NULL,CURDATE(),'debit',3000,'Goal savings current month','upi','SAV-003',0),
(2,6,1,1,NULL,NULL,DATE_SUB(NOW(),INTERVAL 32 DAY),'credit',38000,'Salary','netbanking','U2-SAL-001',1),
(2,6,7,21,18,6,DATE_SUB(NOW(),INTERVAL 28 DAY),'debit',1200,'Grocery','upi','U2-GROC-001',1),
(2,6,8,28,4,7,DATE_SUB(NOW(),INTERVAL 25 DAY),'debit',450,'Cab','upi','U2-CAB-001',1),
(2,7,16,47,NULL,NULL,DATE_SUB(NOW(),INTERVAL 20 DAY),'debit',5000,'Savings','upi','U2-SAV-001',1),
(2,6,1,1,NULL,NULL,DATE_SUB(NOW(),INTERVAL 5 DAY),'credit',38000,'Salary current','netbanking','U2-SAL-002',0);
UPDATE accounts a
JOIN (
    SELECT account_id,
           SUM(CASE WHEN txn_type='credit' THEN amount ELSE -amount END) AS delta
    FROM transactions GROUP BY account_id
) t ON a.account_id = t.account_id
SET a.balance = a.balance + t.delta;
INSERT INTO transaction_tags (transaction_id,tag_id) VALUES
  (1,5),(2,6),(3,1),(4,3),(5,2),(6,6),(7,5),(8,1),(9,5),(10,4),
  (11,5),(12,1),(13,4),(14,1),(15,1),(16,3),(17,4),(18,5),(19,4),(20,5);
INSERT INTO transaction_splits (transaction_id,split_name,split_amount,split_order) VALUES
  (3, 'Breakfast',  400, 1),
  (3, 'Lunch',      900, 2),
  (3, 'Dinner',     900, 3);
INSERT INTO attachments (transaction_id,file_name,file_type,file_url,file_size_kb) VALUES
  (7,'hostel_fee_receipt.pdf','application/pdf','local://receipts/hostel_01.pdf',245),
  (23,'edu_loan_emi.pdf','application/pdf','local://receipts/emi_01.pdf',198),
  (24,'headphones_invoice.jpg','image/jpeg','local://receipts/headph_01.jpg',320);
SET @my = DATE_FORMAT(NOW(),'%Y-%m');
SET @lm = DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 1 MONTH),'%Y-%m');

INSERT INTO budgets (user_id,budget_name,month_year,planned_amount) VALUES
  (1,'Monthly Essentials',@my,15000),
  (1,'Study Budget',@my,8000),
  (1,'Entertainment Budget',@my,2000),
  (1,'Monthly Essentials',@lm,15000),
  (1,'Study Budget',@lm,8000),
  (2,'Monthly Budget',@my,20000);
INSERT INTO budget_items (budget_id,category_id,planned_amount) VALUES
  (1,7,6000),(1,8,3000),(1,6,3000),(1,12,1500),(1,11,1500),
  (2,9,8000),
  (3,13,2000),
  (4,7,6000),(4,8,3000),(4,6,3000),(4,12,1500),(4,11,1500),
  (5,9,8000),
  (6,7,8000),(6,8,4000),(6,9,4000),(6,6,4000);
INSERT INTO goals (user_id,goal_name,target_amount,current_amount,target_date,goal_status,priority,description) VALUES
  (1,'Bike Upgrade',100000,42000,DATE_ADD(CURDATE(),INTERVAL 6 MONTH),'active',2,'Save for Royal Enfield'),
  (1,'Emergency Fund',150000,86000,DATE_ADD(CURDATE(),INTERVAL 10 MONTH),'active',1,'6 months expenses as buffer'),
  (1,'Laptop Upgrade',80000,15000,DATE_ADD(CURDATE(),INTERVAL 8 MONTH),'active',3,'Gaming + Study laptop'),
  (1,'Goa Trip',25000,22000,DATE_ADD(CURDATE(),INTERVAL 2 MONTH),'active',4,'End semester trip'),
  (2,'New Phone',60000,28000,DATE_ADD(CURDATE(),INTERVAL 4 MONTH),'active',2,'iPhone 15'),
  (2,'Emergency Fund',100000,45000,DATE_ADD(CURDATE(),INTERVAL 12 MONTH),'active',1,'Safety net');
INSERT INTO goal_contributions (goal_id,contribution_date,amount,source_note) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 60 DAY),12000,'Monthly save Feb'),
  (1,DATE_SUB(CURDATE(),INTERVAL 30 DAY),15000,'Freelance windfall'),
  (1,DATE_SUB(CURDATE(),INTERVAL 5 DAY),15000,'Salary cut March'),
  (2,DATE_SUB(CURDATE(),INTERVAL 60 DAY),20000,'Systematic saving Feb'),
  (2,DATE_SUB(CURDATE(),INTERVAL 30 DAY),30000,'Bonus received'),
  (2,DATE_SUB(CURDATE(),INTERVAL 5 DAY),36000,'Salary saving March'),
  (3,DATE_SUB(CURDATE(),INTERVAL 30 DAY),8000,'Save March'),
  (3,DATE_SUB(CURDATE(),INTERVAL 5 DAY),7000,'Save April'),
  (4,DATE_SUB(CURDATE(),INTERVAL 20 DAY),12000,'Trip fund'),
  (4,DATE_SUB(CURDATE(),INTERVAL 5 DAY),10000,'Trip fund 2'),
  (5,DATE_SUB(CURDATE(),INTERVAL 60 DAY),14000,'Priya save Feb'),
  (5,DATE_SUB(CURDATE(),INTERVAL 30 DAY),14000,'Priya save Mar'),
  (6,DATE_SUB(CURDATE(),INTERVAL 30 DAY),20000,'Priya emergency fund'),
  (6,DATE_SUB(CURDATE(),INTERVAL 5 DAY),25000,'Priya emergency fund 2');
INSERT INTO recurring_rules (user_id,rule_name,category_id,payee_id,amount,frequency,next_run_date,last_run_date,run_count) VALUES
  (1,'Netflix Subscription',9,7,499,'monthly',DATE_ADD(CURDATE(),INTERVAL 10 DAY),DATE_SUB(CURDATE(),INTERVAL 20 DAY),6),
  (1,'Spotify Premium',13,8,119,'monthly',DATE_ADD(CURDATE(),INTERVAL 12 DAY),DATE_SUB(CURDATE(),INTERVAL 18 DAY),6),
  (1,'Education Loan EMI',19,NULL,6200,'monthly',DATE_ADD(CURDATE(),INTERVAL 8 DAY),DATE_SUB(CURDATE(),INTERVAL 22 DAY),12),
  (1,'Gym Membership',15,19,1200,'monthly',DATE_ADD(CURDATE(),INTERVAL 5 DAY),DATE_SUB(CURDATE(),INTERVAL 25 DAY),3),
  (1,'Airtel Postpaid',12,20,799,'monthly',DATE_ADD(CURDATE(),INTERVAL 15 DAY),DATE_SUB(CURDATE(),INTERVAL 15 DAY),12),
  (2,'Netflix Subscription',9,7,499,'monthly',DATE_ADD(CURDATE(),INTERVAL 11 DAY),DATE_SUB(CURDATE(),INTERVAL 19 DAY),4);
INSERT INTO bills (user_id,bill_name,due_day,amount,status,auto_pay,category_id,payee_id,recurring_rule_id) VALUES
  (1,'Hostel Fee',5,12000,'paid',0,6,5,NULL),
  (1,'Internet Bill',12,799,'due',1,12,13,5),
  (1,'Netflix',18,499,'due',1,9,7,1),
  (1,'Gym',25,1200,'due',0,15,19,4),
  (1,'Education Loan EMI',8,6200,'due',1,19,NULL,3),
  (2,'Hostel Fee',5,10000,'due',0,6,5,NULL),
  (2,'Netflix',18,499,'due',1,9,7,6);
INSERT INTO bill_payments (bill_id,paid_on,amount,payment_method) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 25 DAY),12000,'upi');
UPDATE bills SET status='paid' WHERE bill_id=1;
INSERT INTO reminders (user_id,title,reminder_date,reminder_time,status,linked_bill_id) VALUES
  (1,'Pay Internet Bill',DATE_ADD(CURDATE(),INTERVAL 3 DAY),'09:00:00','pending',2),
  (1,'Education Loan EMI Due',DATE_ADD(CURDATE(),INTERVAL 2 DAY),'10:00:00','pending',5),
  (1,'Netflix renewal',DATE_ADD(CURDATE(),INTERVAL 8 DAY),'09:00:00','pending',3),
  (2,'Hostel Fee Due',DATE_ADD(CURDATE(),INTERVAL 5 DAY),'09:00:00','pending',6);
INSERT INTO notifications (user_id,message,notification_type,is_read) VALUES
  (1,'Salary credited: ₹45,000','income',1),
  (1,'Budget Alert: Food spending 85% of limit','budget',0),
  (1,'Goal Milestone: Emergency Fund reached 57%','goal',0),
  (1,'Bill Due in 3 days: Internet ₹799','reminder',0),
  (1,'Education Loan EMI due in 2 days','alert',0),
  (2,'Salary credited: ₹38,000','income',1),
  (2,'New Goal created: New Phone','goal',1);
INSERT INTO loans (user_id,lender_name,loan_type,principal_amount,interest_rate,emi_amount,tenure_months,start_date,end_date,balance_remaining,status,account_id) VALUES
  (1,'SBI Education Loan','education',250000,10.5,6200,48,DATE_SUB(CURDATE(),INTERVAL 400 DAY),DATE_ADD(CURDATE(),INTERVAL 1080 DAY),198000,'active',2),
  (3,'HDFC Home Loan','home',5000000,8.4,43500,240,DATE_SUB(CURDATE(),INTERVAL 1095 DAY),DATE_ADD(CURDATE(),INTERVAL 6480 DAY),4450000,'active',8);
INSERT INTO loan_payments (loan_id,payment_date,amount,principal_component,interest_component,notes) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 60 DAY),6200,4020,2180,'EMI month -2'),
  (1,DATE_SUB(CURDATE(),INTERVAL 30 DAY),6200,4055,2145,'EMI month -1'),
  (2,DATE_SUB(CURDATE(),INTERVAL 60 DAY),43500,14250,29250,'EMI month -2'),
  (2,DATE_SUB(CURDATE(),INTERVAL 30 DAY),43500,14370,29130,'EMI month -1');
INSERT INTO loan_emi_schedule (loan_id,emi_number,due_date,emi_amount,principal_component,interest_component,balance_after,status) VALUES
  (1,1, DATE_SUB(CURDATE(),INTERVAL 365 DAY), 6200, 3700, 2500, 246300,'paid'),
  (1,2, DATE_SUB(CURDATE(),INTERVAL 335 DAY), 6200, 3732, 2468, 242568,'paid'),
  (1,3, DATE_SUB(CURDATE(),INTERVAL 305 DAY), 6200, 3765, 2435, 238803,'paid'),
  (1,4, DATE_SUB(CURDATE(),INTERVAL 275 DAY), 6200, 3798, 2402, 235005,'paid'),
  (1,5, DATE_SUB(CURDATE(),INTERVAL 245 DAY), 6200, 3832, 2368, 231173,'paid'),
  (1,6, DATE_SUB(CURDATE(),INTERVAL 215 DAY), 6200, 3866, 2334, 227307,'paid'),
  (1,7, DATE_SUB(CURDATE(),INTERVAL 185 DAY), 6200, 3900, 2300, 223407,'paid'),
  (1,8, DATE_SUB(CURDATE(),INTERVAL 155 DAY), 6200, 3934, 2266, 219473,'paid'),
  (1,9, DATE_SUB(CURDATE(),INTERVAL 125 DAY), 6200, 3969, 2231, 215504,'paid'),
  (1,10,DATE_SUB(CURDATE(),INTERVAL 95 DAY),  6200, 4004, 2196, 211500,'paid'),
  (1,11,DATE_SUB(CURDATE(),INTERVAL 65 DAY),  6200, 4020, 2180, 207480,'paid'),
  (1,12,DATE_SUB(CURDATE(),INTERVAL 35 DAY),  6200, 4055, 2145, 203425,'paid'),
  (1,13,DATE_ADD(CURDATE(),INTERVAL 8 DAY),   6200, 4091, 2109, 199334,'pending'),
  (1,14,DATE_ADD(CURDATE(),INTERVAL 38 DAY),  6200, 4128, 2072, 195206,'pending'),
  (1,15,DATE_ADD(CURDATE(),INTERVAL 68 DAY),  6200, 4165, 2035, 191041,'pending');
INSERT INTO investment_accounts (user_id,platform_name,account_name,risk_profile,demat_id) VALUES
  (1,'Groww','Long Term Portfolio','moderate','IN1234567890'),
  (1,'Zerodha','Active Trading','aggressive','IN0987654321'),
  (3,'Zerodha','Retirement Portfolio','conservative','IN1111222233');
INSERT INTO investments (inv_account_id,investment_name,ticker_symbol,asset_class,units_held,avg_price,current_price) VALUES
  (1,'Nifty 50 ETF','NIFTYBEES','etf',40,215.50,248.30),
  (1,'SBI Bluechip Fund',NULL,'mutual_fund',120,42.00,50.20),
  (1,'HDFC NIFTY 100',NULL,'mutual_fund',50,85.00,98.50),
  (2,'Infosys Limited','INFY','equity',10,1350.00,1520.00),
  (2,'TCS Limited','TCS','equity',5,3200.00,3580.00),
  (2,'Reliance Industries','RELIANCE','equity',8,2400.00,2750.00),
  (3,'SGB Gold Bond','SGB2024','gold',4,5800.00,6200.00),
  (3,'PPF Account',NULL,'bond',1,450000.00,478000.00);
INSERT INTO investment_transactions (investment_id,txn_date,txn_type,units,unit_price,amount,charges,notes) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 90 DAY),'buy',20,212.00,4240.00,20,'Initial purchase'),
  (1,DATE_SUB(CURDATE(),INTERVAL 60 DAY),'buy',20,219.00,4380.00,20,'SIP addition'),
  (2,DATE_SUB(CURDATE(),INTERVAL 90 DAY),'buy',80,41.50,3320.00,30,'Initial purchase'),
  (2,DATE_SUB(CURDATE(),INTERVAL 60 DAY),'buy',40,42.50,1700.00,15,'SIP addition'),
  (2,DATE_SUB(CURDATE(),INTERVAL 15 DAY),'dividend',NULL,NULL,120.00,0,'Quarterly dividend'),
  (4,DATE_SUB(CURDATE(),INTERVAL 45 DAY),'buy',5,1340.00,6700.00,50,'Infosys purchase'),
  (4,DATE_SUB(CURDATE(),INTERVAL 15 DAY),'buy',5,1360.00,6800.00,50,'Infosys addition'),
  (5,DATE_SUB(CURDATE(),INTERVAL 45 DAY),'buy',5,3200.00,16000.00,100,'TCS purchase'),
  (6,DATE_SUB(CURDATE(),INTERVAL 30 DAY),'buy',8,2400.00,19200.00,80,'Reliance purchase');
INSERT INTO investment_portfolio_snapshots (user_id,snapshot_date,total_invested,current_value,total_gain_loss,gain_loss_pct) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 60 DAY),45000,47200,2200,4.89),
  (1,DATE_SUB(CURDATE(),INTERVAL 30 DAY),55000,58400,3400,6.18),
  (1,CURDATE(),62000,68500,6500,10.48),
  (3,DATE_SUB(CURDATE(),INTERVAL 30 DAY),480000,512000,32000,6.67),
  (3,CURDATE(),480000,526000,46000,9.58);
INSERT INTO exchange_rates (base_currency_code,quote_currency_code,rate_value,rate_date) VALUES
  ('INR','USD',0.012000,CURDATE()),
  ('USD','INR',83.200000,CURDATE()),
  ('INR','EUR',0.011000,CURDATE()),
  ('EUR','INR',89.500000,CURDATE()),
  ('INR','GBP',0.009500,CURDATE()),
  ('GBP','INR',105.300000,CURDATE()),
  ('USD','EUR',0.921000,CURDATE()),
  ('EUR','USD',1.085000,CURDATE());
INSERT INTO monthly_summaries (user_id,month_year,total_income,total_expense,net_savings,savings_rate,notes) VALUES
  (1,DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 2 MONTH),'%Y-%m'),53000,26800,26200,49.43,'Good saving month'),
  (1,DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 1 MONTH),'%Y-%m'),50820,31718,19102,37.59,'High expense due to electronics'),
  (1,DATE_FORMAT(NOW(),'%Y-%m'),48000,10608,37392,77.90,'Month in progress'),
  (2,DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 1 MONTH),'%Y-%m'),38000,22000,16000,42.11,'Regular month'),
  (2,DATE_FORMAT(NOW(),'%Y-%m'),38000,3200,34800,91.58,'Month in progress');
INSERT INTO cashflow_forecasts (user_id,forecast_month,expected_income,expected_expense,confidence_score) VALUES
  (1,DATE_FORMAT(DATE_ADD(NOW(),INTERVAL 1 MONTH),'%Y-%m'),46000,29000,82.00),
  (1,DATE_FORMAT(DATE_ADD(NOW(),INTERVAL 2 MONTH),'%Y-%m'),46000,31000,74.00),
  (2,DATE_FORMAT(DATE_ADD(NOW(),INTERVAL 1 MONTH),'%Y-%m'),38000,22000,85.00);
INSERT INTO insurance_policies (user_id,policy_name,insurance_type,provider_name,policy_number,premium_amount,premium_frequency,coverage_amount,start_date,end_date,status,nominee_name) VALUES
  (1,'Star Health Student','health','Star Health Insurance','SH2024-00112',5200,'yearly',500000,DATE_SUB(CURDATE(),INTERVAL 180 DAY),DATE_ADD(CURDATE(),INTERVAL 185 DAY),'active','Rajesh Mishra'),
  (1,'Bike Insurance','vehicle','Bajaj Allianz','BA2023-77321',3800,'yearly',100000,DATE_SUB(CURDATE(),INTERVAL 90 DAY),DATE_ADD(CURDATE(),INTERVAL 275 DAY),'active','Chirag Mishra'),
  (3,'LIC Jeevan Anand','life','LIC of India','LIC-2018-44556',18000,'yearly',2500000,DATE_SUB(CURDATE(),INTERVAL 2190 DAY),DATE_ADD(CURDATE(),INTERVAL 12775 DAY),'active','Spouse'),
  (3,'Apollo Health Plus','health','Apollo Munich','AH2023-99001',12000,'yearly',1000000,DATE_SUB(CURDATE(),INTERVAL 365 DAY),CURDATE(),'active','Family');
INSERT INTO insurance_premiums (policy_id,due_date,paid_date,amount,status) VALUES
  (1,DATE_SUB(CURDATE(),INTERVAL 180 DAY),DATE_SUB(CURDATE(),INTERVAL 180 DAY),5200,'paid'),
  (1,DATE_ADD(CURDATE(),INTERVAL 185 DAY),NULL,5200,'pending'),
  (2,DATE_SUB(CURDATE(),INTERVAL 90 DAY),DATE_SUB(CURDATE(),INTERVAL 90 DAY),3800,'paid'),
  (3,DATE_SUB(CURDATE(),INTERVAL 365 DAY),DATE_SUB(CURDATE(),INTERVAL 365 DAY),18000,'paid'),
  (3,CURDATE(),NULL,18000,'pending'),
  (4,DATE_SUB(CURDATE(),INTERVAL 365 DAY),DATE_SUB(CURDATE(),INTERVAL 365 DAY),12000,'paid');
INSERT INTO tax_records (user_id,financial_year,total_income,total_deductions,taxable_income,tax_paid,tax_refund,itr_filed,itr_filed_date,regime,notes) VALUES
  (1,'2023-2024',540000,50000,490000,14500,0,1,'2024-07-15','new','No tax slab applicable, saved via 80C'),
  (1,'2024-2025',562000,75000,487000,13000,0,0,NULL,'new','Filing pending'),
  (3,'2023-2024',1440000,200000,1240000,180000,12000,1,'2024-07-20','old','Refund under process'),
  (3,'2024-2025',1500000,200000,1300000,195000,0,0,NULL,'new','Planning to file');
INSERT INTO financial_reports (user_id,report_type,report_period,report_data) VALUES
  (1,'monthly',DATE_FORMAT(DATE_SUB(NOW(),INTERVAL 1 MONTH),'%Y-%m'),
   JSON_OBJECT('income',50820,'expense',31718,'savings',19102,'top_expense','Rent')),
  (1,'quarterly','Q4-2024',
   JSON_OBJECT('income',153000,'expense',88000,'savings',65000,'savings_rate',42.5)),
  (3,'annual','2024',
   JSON_OBJECT('income',1500000,'expense',900000,'investments',300000,'net_worth',5200000));
INSERT INTO audit_logs (user_id,table_name,action_name,details) VALUES
  (1,'app_users','LOGIN','User Chirag Mishra logged in'),
  (1,'transactions','INSERT','Added salary credit ₹45000'),
  (1,'budgets','INSERT','Created Monthly Essentials budget'),
  (1,'goals','INSERT','Created Bike Upgrade goal'),
  (NULL,'seed','INSERT','Initial seed data loaded successfully'),
  (2,'app_users','LOGIN','User Priya Sharma logged in');