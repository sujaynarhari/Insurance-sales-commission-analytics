-- Insurance Sales & Commission Analytics

create database insurance_analytics;
use insurance_analytics;
select database();

create table customers (
customer_id varchar(20) primary key,
customer_name varchar(100),
gender varchar(10),
age int,
city varchar(50),
income_band varchar(30));
show tables;
describe customers;

show variables like 'local_infile';	
set global local_infile=1;

load data local infile 'C:/raw_data SQL project/customers.csv'
into table customers
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) from customers;

Select * from customers limit 10;

-- MISSING VALUES:
Select sum(customer_id is null) as missing_customer_id,
sum(customer_name is null) as missing_customer_name,
sum(gender is null) as missing_gender,
sum(age is null) as missing_age,
sum(city is null) as missing_city,
sum(income_band is null) as missing_income_band from customers;

-- DUPLICATE CUSTOMERS:
select customer_id, count(*) as duplicate_count
from customers
group by customer_id
having count(*) > 1;

select min(age) as minimum_age, max(age) as maximum_age, avg(age) as average_age
from customers;

select gender,	count(*) as customer_count from customers
group by gender order by customer_count desc;

select city, count(*) as customer_count from customers
group by city order by customer_count desc;

select income_band, count(*) as customer_count from customers
group by income_band order by customer_count desc;

create table agents(
agent_id varchar(20) primary key,
agent_name varchar(100),
branch_id varchar(20),
channel varchar(30),
joining_date date);

show tables;
describe agents;

load data local infile 'C:/raw_data SQL project/agents.csv'
into table agents
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) as Total_agents from agents;
Select * from agents;

select agent_id, count(*) as duplicate_count
from agents
group by agent_id
having count(*) > 1;

select channel, count(*) as agent_count from agents
group by channel order by agent_count desc;

select min(joining_date) as earliest_joining_date,
max(joining_date) as latest_joining_date from agents;

Select sum(agent_id is null) as missing_agent_id,
sum(agent_name is null) as missing_agent_name,
sum(branch_id is null) as missing_branch_id,
sum(channel is null) as missing_channel,
sum(joining_date is null) as missing_joining_date from agents;

create table branches(
branch_id varchar(20) primary key,
branch_name varchar(100),
city varchar(50),
region varchar(50));

load data local infile 'C:/raw_data SQL project/branches.csv'
into table branches
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

Select * from branches;

Select count(*) from branches;

select branch_id, count(*) as duplicate_count
from branches group by branch_id having count(*) > 1;

select city, count(*) as city_count
from branches group by city order by city_count desc;

select region, count(*) as branch_count
from branches group by region order by branch_count desc;

create table products(
product_id varchar(20) primary key,
product_name varchar(100),
product_type varchar(50),
commission_rate decimal(5,2));

show tables;



load data local infile 'C:/raw_data SQL project/products.csv'
into table products
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select * from products;

select product_type, count(*) as product_count from products group by product_type order by product_count desc;

select min(commission_rate) as minimum_commission_rate,
max(commission_rate) as maximum_commission_rate from products;

create table policies(
policy_id varchar(20) primary key,
customer_id varchar(20),
agent_id varchar(20),
product_id varchar(20),
policy_issue_date date,
premium_frequency varchar(30),
premium_amount decimal(12,2),
sum_assured decimal (12,2),
policy_status varchar(30));

show tables;

load data local infile 'C:/raw_data SQL project/policies.csv'
into table policies
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) as total_policies from policies; 

Select * from policies limit 10;

select policy_id, count(*) as duplicate_count from policies group by policy_id having count(*) > 1;

select policy_status, count(*) as policy_count from policies group by policy_status order by policy_count desc;

select sum(premium_amount) as total_premium,
avg(premium_amount) as average_premium,
min(premium_amount) as minimum_premium,
max(premium_amount) as maximum_premium from policies;

-- 01. Which agents generated the highest premium?

Select a.agent_id, a.agent_name, count(p.policy_id) as total_policies,
sum(p.premium_amount) as total_premium from policies p
join agents a on p.agent_id=a.agent_id group by a.agent_id, a.agent_name
order by total_premium desc limit 10;

-- 02. Which insurance products generated the highest premium?

select pr.product_name, pr.product_type, count(p.policy_id) as total_policies,
sum(p.premium_amount) as total_premium from policies p join products pr
on p.product_id=pr.product_id group by pr.product_id, pr.product_name, pr.product_type
order by total_premium desc;

-- 03. Which agents have sold the highest number of Active policies?

select a.agent_id, a.agent_name, count(p.policy_id) as active_policies
from policies p join agents a on p.agent_id=a.agent_id
where p.policy_status='Active' group by a.agent_id, a.agent_name order by active_policies desc limit 10;

-- 04. Which branches generated the highest total premium?

select b.branch_id, b.branch_name, sum(p.premium_amount) as total_premium
from policies p join agents a on p.agent_id=a.agent_id join branches b on a.branch_id=b.branch_id group by 
b.branch_id, b.branch_name, b.city, b.region;


-- 05. Which region contributes the highest premium revenue?

Select b.region, count(p.policy_id) as total_policies,
sum(p.premium_amount) as total_premium from policies p join agents a
on p.agent_id=a.agent_id join branches b on a.branch_id=b.branch_id group by b.region order by total_premium desc;

-- 06. Which agents have sold more than 50 policies?

select a.agent_id, a.agent_name, count(p.policy_id) as total_policies
from policies p join agents a on p.agent_id=a.agent_id group by a.agent_id, a.agent_name
having count(p.policy_id) > 50
order by total_policies desc;

-- 07. Which products generated more than ₹33 million in premium?

SELECT pr.product_name, pr.product_type, COUNT(p.policy_id) AS total_policies, SUM(p.premium_amount) AS total_premium
FROM policies p JOIN products pr ON p.product_id = pr.product_id
GROUP BY pr.product_id, pr.product_name, pr.product_type
HAVING SUM(p.premium_amount) > 33000000 ORDER BY total_premium DESC;

-- 08. Which premium frequency is most preferred by customers?

SELECT premium_frequency, COUNT(policy_id) AS total_policies
FROM policies GROUP BY premium_frequency ORDER BY total_policies DESC;

-- 09. What is the premium generated by each policy status?

SELECT policy_status, COUNT(policy_id) AS total_policies, SUM(premium_amount) AS total_premium
FROM policies GROUP BY policy_status ORDER BY total_premium DESC;

-- 10. Which cities generated the highest premium?

SELECT b.city, COUNT(p.policy_id) AS total_policies,
SUM(p.premium_amount) AS total_premium FROM policies p
JOIN agents a ON p.agent_id = a.agent_id JOIN branches b
ON a.branch_id = b.branch_id GROUP BY b.city ORDER BY total_premium DESC;

-- 11. Which products have the highest average premium?

SELECT pr.product_name, AVG(p.premium_amount) AS average_premium
FROM policies p JOIN products pr ON p.product_id = pr.product_id
GROUP BY pr.product_name ORDER BY average_premium DESC;

-- 12. Which agents sold ULIP products the most?

SELECT a.agent_id, a.agent_name, COUNT(p.policy_id) AS total_ulip_policies
FROM policies p JOIN agents a ON p.agent_id = a.agent_id
JOIN products pr ON p.product_id = pr.product_id
WHERE pr.product_type = 'ULIP' GROUP BY a.agent_id, a.agent_name
ORDER BY total_ulip_policies DESC LIMIT 10;

create table commissions (
commission_id varchar(20) primary key,
policy_id varchar(20),
agent_id varchar(20),
commission_month date,
premium_amount decimal(12,2),
commission_rate decimal(5,2),
expected_commission decimal(12,2),
actual_commission decimal(12,2),
payout_status varchar(30));

SHOW TABLES;
DESCRIBE commissions;

Select * from commissions;

load data local infile 'C:/raw_data SQL project/customers.csv'
into table customers
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

SELECT COUNT(*) AS total_commissions
FROM commissions;

SELECT commission_id,
       COUNT(*) AS duplicate_count
FROM commissions
GROUP BY commission_id
HAVING COUNT(*) > 1;

SELECT
SUM(commission_id IS NULL) AS missing_commission_id,
SUM(policy_id IS NULL) AS missing_policy_id,
SUM(agent_id IS NULL) AS missing_agent_id,
SUM(commission_month IS NULL) AS missing_month,
SUM(expected_commission IS NULL) AS missing_expected,
SUM(actual_commission IS NULL) AS missing_actual,
SUM(payout_status IS NULL) AS missing_status
FROM commissions;

CREATE TABLE payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    policy_id VARCHAR(20),
    payment_date DATE,
    payment_amount DECIMAL(12,2),
    payment_status VARCHAR(30)
);

LOAD DATA LOCAL INFILE 'C:/raw_data SQL project/payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_payments
FROM payments;

SELECT *
FROM payments
LIMIT 10;

SELECT payment_id,
       COUNT(*) AS duplicate_count
FROM payments
GROUP BY payment_id
HAVING COUNT(*) > 1;

SELECT
SUM(payment_id IS NULL) AS missing_payment_id,
SUM(policy_id IS NULL) AS missing_policy_id,
SUM(payment_date IS NULL) AS missing_payment_date,
SUM(payment_amount IS NULL) AS missing_payment_amount,
SUM(payment_status IS NULL) AS missing_payment_status
FROM payments;

CREATE TABLE claims (
    claim_id VARCHAR(20) PRIMARY KEY,
    policy_id VARCHAR(20),
    claim_date DATE,
    claim_type VARCHAR(50),
    claim_amount DECIMAL(12,2),
    claim_status VARCHAR(30)
);

LOAD DATA LOCAL INFILE 'C:/raw_data SQL project/claims.csv'
INTO TABLE claims
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_claims
FROM claims;

SELECT *
FROM claims
LIMIT 10;

SELECT claim_id,
       COUNT(*) AS duplicate_count
FROM claims
GROUP BY claim_id
HAVING COUNT(*) > 1;

SELECT
SUM(claim_id IS NULL) AS missing_claim_id,
SUM(policy_id IS NULL) AS missing_policy_id,
SUM(claim_date IS NULL) AS missing_claim_date,
SUM(claim_type IS NULL) AS missing_claim_type,
SUM(claim_amount IS NULL) AS missing_claim_amount,
SUM(claim_status IS NULL) AS missing_claim_status
FROM claims;

-- 13. Which agents earned the highest actual commission?

SELECT
    a.agent_id,
    a.agent_name,
    SUM(c.actual_commission) AS total_commission
FROM commissions c
JOIN agents a
ON c.agent_id = a.agent_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_commission DESC
LIMIT 10;

-- 14. Which agents have the highest expected commission?

SELECT
    a.agent_id,
    a.agent_name,
    SUM(c.expected_commission) AS expected_commission
FROM commissions c
JOIN agents a
ON c.agent_id = a.agent_id
GROUP BY a.agent_id, a.agent_name
ORDER BY expected_commission DESC
LIMIT 10;

-- 15. Which agents have commission differences (Expected vs Actual)?

SELECT
    a.agent_id,
    a.agent_name,
    SUM(c.expected_commission) AS expected,
    SUM(c.actual_commission) AS actual,
    SUM(c.expected_commission - c.actual_commission) AS difference
FROM commissions c
JOIN agents a
ON c.agent_id = a.agent_id
GROUP BY a.agent_id, a.agent_name
ORDER BY difference DESC;

-- 16. What is the payout status distribution?

SELECT
    payout_status,
    COUNT(*) AS total
FROM commissions
GROUP BY payout_status
ORDER BY total DESC;

-- 17. How many payments are Successful, Pending, or Failed?

SELECT payment_status,
       COUNT(*) AS total_payments
FROM payments
GROUP BY payment_status
ORDER BY total_payments DESC;

-- 18. What is the total, average, minimum, and maximum payment amount?
	
SELECT
SUM(payment_amount) AS total_payment,
AVG(payment_amount) AS average_payment,
MIN(payment_amount) AS minimum_payment,
MAX(payment_amount) AS maximum_payment
FROM payments;

-- 19. How much payment amount was collected each month?    

SELECT
YEAR(payment_date) AS year,
MONTH(payment_date) AS month,
SUM(payment_amount) AS total_payment
FROM payments
GROUP BY YEAR(payment_date), MONTH(payment_date)
ORDER BY year, month;

-- 20.How many payments were successful and how many failed?

SELECT
payment_status,
COUNT(*) AS total_payments
FROM payments
WHERE payment_status IN ('Successful', 'Failed')
GROUP BY payment_status;

-- 21. Which payment status contributed the most payment value?

SELECT payment_status,
SUM(payment_amount) AS total_payment
FROM payments GROUP BY payment_status ORDER BY total_payment DESC;

ALTER TABLE policies
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE policies
ADD CONSTRAINT fk_agent
FOREIGN KEY (agent_id)
REFERENCES agents(agent_id);

ALTER TABLE policies
ADD CONSTRAINT fk_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE agents
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id)
REFERENCES branches(branch_id);

ALTER TABLE commissions
ADD CONSTRAINT fk_commission_policy
FOREIGN KEY (policy_id)
REFERENCES policies(policy_id);

ALTER TABLE payments
ADD CONSTRAINT fk_payment_policy
FOREIGN KEY (policy_id)
REFERENCES policies(policy_id);

ALTER TABLE claims
ADD CONSTRAINT fk_claim_policy
FOREIGN KEY (policy_id)
REFERENCES policies(policy_id);

-- 22. How many claims are Approved, Pending, or Rejected?

SELECT claim_status, COUNT(*) AS total_claims
FROM claims GROUP BY claim_status
ORDER BY total_claims DESC;

-- 23. What is the total claim amount, average claim amount, minimum claim amount, and maximum claim amount?

SELECT SUM(claim_amount) AS total_claim_amount,
AVG(claim_amount) AS average_claim_amount,
MIN(claim_amount) AS minimum_claim_amount, MAX(claim_amount) AS maximum_claim_amount
FROM claims;

-- 24. Which insurance products have the highest claim amounts?

SELECT pr.product_name, pr.product_type, COUNT(c.claim_id) AS total_claims, SUM(c.claim_amount) AS total_claim_amount
FROM claims c JOIN policies p ON c.policy_id = p.policy_id
JOIN products pr ON p.product_id = pr.product_id
GROUP BY pr.product_id, pr.product_name, pr.product_type
ORDER BY total_claim_amount DESC;

-- 25. Which regions have the highest claim amounts?

SELECT b.region, COUNT(c.claim_id) AS total_claims, SUM(c.claim_amount) AS total_claim_amount
FROM claims c JOIN policies p ON c.policy_id = p.policy_id
JOIN agents a ON p.agent_id = a.agent_id
JOIN branches b ON a.branch_id = b.branch_id
GROUP BY b.region ORDER BY total_claim_amount DESC;

-- 26. Which customers have the highest claim amounts?

SELECT cu.customer_id, cu.customer_name, COUNT(c.claim_id) AS total_claims, SUM(c.claim_amount) AS total_claim_amount
FROM claims c JOIN policies p ON c.policy_id = p.policy_id
JOIN customers cu ON p.customer_id = cu.customer_id
GROUP BY cu.customer_id, cu.customer_name
ORDER BY total_claim_amount DESC LIMIT 10;

-- 27. Which insurance agents have generated the highest claim amounts?

SELECT a.agent_id, a.agent_name, COUNT(c.claim_id) AS total_claims, SUM(c.claim_amount) AS total_claim_amount
FROM claims c JOIN policies p ON c.policy_id = p.policy_id
JOIN agents a ON p.agent_id = a.agent_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_claim_amount DESC LIMIT 10;

-- 28. What is the claim amount by policy status?

SELECT
    p.policy_status,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
GROUP BY p.policy_status
ORDER BY total_claim_amount DESC;

-- 29. Which policy has the highest claim amount?

SELECT
    c.claim_id,
    c.policy_id,
    c.claim_amount,
    c.claim_status
FROM claims c
ORDER BY c.claim_amount DESC
LIMIT 10;

-- 30. How do claims change over time?

SELECT
    YEAR(c.claim_date) AS claim_year,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount
FROM claims c
GROUP BY YEAR(c.claim_date)
ORDER BY claim_year;

-- 31. Which products have the highest number of claims?

SELECT
    pr.product_name,
    pr.product_type,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN products pr
    ON p.product_id = pr.product_id
GROUP BY
    pr.product_id,
    pr.product_name,
    pr.product_type
ORDER BY total_claims DESC;

-- 32. Which claim statuses have the highest average claim amount?

SELECT
    claim_status,
    COUNT(claim_id) AS total_claims,
    SUM(claim_amount) AS total_claim_amount,
    AVG(claim_amount) AS average_claim_amount
FROM claims
GROUP BY claim_status
ORDER BY average_claim_amount DESC;

-- 33. What is the total commission generated?

Select * from commissions limit 10;
SELECT
    COUNT(*) AS total_commission_records,
    SUM(actual_commission) AS total_commission,
    AVG(actual_commission) AS average_commission,
    MIN(actual_commission) AS minimum_commission,
    MAX(actual_commission) AS maximum_commission
FROM commissions;

-- 34. Which agents generated the highest commission?

SELECT
    a.agent_id,
    a.agent_name,
    COUNT(c.commission_id) AS total_commissions,
    SUM(c.actual_commission) AS total_actual_commission
FROM commissions c
JOIN agents a
    ON c.agent_id = a.agent_id
GROUP BY
    a.agent_id,
    a.agent_name
ORDER BY total_actual_commission DESC
LIMIT 10;

-- 35. What is the payout status distribution (Paid vs Exception)?

SELECT payout_status, COUNT(*) AS total_records, SUM(actual_commission) AS total_actual_commission
FROM commissions GROUP BY payout_status ORDER BY total_records DESC;

-- 36. What is the total difference between expected commission and actual commission?

SELECT
    SUM(expected_commission) AS total_expected_commission,
    SUM(actual_commission) AS total_actual_commission,
    SUM(expected_commission - actual_commission) AS total_commission_difference
FROM commissions;

-- 37. Which agents have the largest commission discrepancies?

SELECT
    a.agent_id,
    a.agent_name,
    SUM(c.expected_commission) AS expected_commission,
    SUM(c.actual_commission) AS actual_commission,
    SUM(c.expected_commission - c.actual_commission) AS commission_difference
FROM commissions c
JOIN agents a
    ON c.agent_id = a.agent_id
GROUP BY
    a.agent_id,
    a.agent_name
ORDER BY commission_difference DESC
LIMIT 10;

-- 38. Which commission records have payout exceptions?

SELECT
    commission_id,
    policy_id,
    agent_id,
    expected_commission,
    actual_commission,
    expected_commission - actual_commission AS difference,
    payout_status
FROM commissions
WHERE payout_status = 'Exception'
ORDER BY ABS(expected_commission - actual_commission) DESC
LIMIT 20;

-- 39. What percentage of commissions were paid correctly?

SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN expected_commission = actual_commission THEN 1
        ELSE 0
    END) AS matching_records,
    ROUND(
        100.0 * SUM(CASE
            WHEN expected_commission = actual_commission THEN 1
            ELSE 0
        END) / COUNT(*),
        2
    ) AS accuracy_percentage
FROM commissions;

-- 40. How much total commission was underpaid and how much was overpaid?

SELECT
    SUM(
        CASE
            WHEN expected_commission > actual_commission
            THEN expected_commission - actual_commission
            ELSE 0
        END
    ) AS total_underpayment,

    SUM(
        CASE
            WHEN actual_commission > expected_commission
            THEN actual_commission - expected_commission
            ELSE 0
        END
    ) AS total_overpayment

FROM commissions;

-- 41. How does actual commission change month by month?

SELECT
    DATE_FORMAT(commission_month, '%Y-%m') AS commission_month,
    COUNT(*) AS total_records,
    SUM(actual_commission) AS total_actual_commission
FROM commissions
GROUP BY DATE_FORMAT(commission_month, '%Y-%m')
ORDER BY commission_month;

-- 42. How does the commission discrepancy change month by month?

SELECT
    DATE_FORMAT(commission_month, '%Y-%m') AS commission_month,
    SUM(expected_commission) AS expected_commission,
    SUM(actual_commission) AS actual_commission,
    SUM(expected_commission - actual_commission) AS commission_difference
FROM commissions
GROUP BY DATE_FORMAT(commission_month, '%Y-%m')
ORDER BY commission_month;

-- 43. How much expected and actual commission is associated with each payout status?

SELECT
    payout_status,
    COUNT(*) AS total_records,
    SUM(expected_commission) AS expected_commission,
    SUM(actual_commission) AS actual_commission,
    SUM(expected_commission - actual_commission) AS commission_difference
FROM commissions
GROUP BY payout_status
ORDER BY commission_difference DESC;

-- 44. Which sales channel generates the highest commission?

SELECT
    a.channel,
    COUNT(c.commission_id) AS total_commission_records,
    SUM(c.actual_commission) AS total_actual_commission,
    AVG(c.actual_commission) AS average_commission
FROM commissions c
JOIN agents a
    ON c.agent_id = a.agent_id
GROUP BY a.channel
ORDER BY total_actual_commission DESC;

-- 45. Which agents have the highest average commission per transaction?

SELECT
    a.agent_id,
    a.agent_name,
    COUNT(c.commission_id) AS total_commission_records,
    SUM(c.actual_commission) AS total_actual_commission,
    AVG(c.actual_commission) AS average_commission
FROM commissions c
JOIN agents a
    ON c.agent_id = a.agent_id
GROUP BY
    a.agent_id,
    a.agent_name
HAVING COUNT(c.commission_id) >= 10
ORDER BY average_commission DESC
LIMIT 10;

-- 46. Which commission rates generate the highest actual commission?

SELECT
    commission_rate,
    COUNT(*) AS total_records,
    SUM(premium_amount) AS total_premium,
    SUM(expected_commission) AS total_expected_commission,
    SUM(actual_commission) AS total_actual_commission
FROM commissions
GROUP BY commission_rate
ORDER BY total_actual_commission DESC;

-- 47. Which insurance products generate the highest actual commission?

SELECT
    pr.product_id,
    pr.product_name,
    pr.product_type,
    COUNT(c.commission_id) AS total_commission_records,
    SUM(c.premium_amount) AS total_premium,
    SUM(c.actual_commission) AS total_actual_commission
FROM commissions c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN products pr
    ON p.product_id = pr.product_id
GROUP BY
    pr.product_id,
    pr.product_name,
    pr.product_type
ORDER BY total_actual_commission DESC;

-- 48. Which agents have the highest total commission shortfall or excess?

SELECT
    a.agent_id,
    a.agent_name,
    COUNT(c.commission_id) AS total_records,
    SUM(c.expected_commission) AS total_expected_commission,
    SUM(c.actual_commission) AS total_actual_commission,
    SUM(c.expected_commission - c.actual_commission) AS total_difference
FROM commissions c
JOIN agents a
    ON c.agent_id = a.agent_id
GROUP BY
    a.agent_id,
    a.agent_name
ORDER BY total_difference DESC
LIMIT 10;

-- 49. What is the distribution of claims by claim status?

SELECT
    claim_status,
    COUNT(*) AS total_claims,
    SUM(claim_amount) AS total_claim_amount,
    AVG(claim_amount) AS average_claim_amount
FROM claims
GROUP BY claim_status
ORDER BY total_claim_amount DESC;

-- 50. What percentage of total claims are approved?

SELECT
    COUNT(*) AS total_claims,

    SUM(
        CASE
            WHEN claim_status = 'Approved'
            THEN 1
            ELSE 0
        END
    ) AS approved_claims,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN claim_status = 'Approved'
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS approval_rate
FROM claims;

-- 51. Which insurance products have the highest total claim amount?

SELECT
    pr.product_id,
    pr.product_name,
    pr.product_type,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount,
    AVG(c.claim_amount) AS average_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN products pr
    ON p.product_id = pr.product_id
GROUP BY
    pr.product_id,
    pr.product_name,
    pr.product_type
ORDER BY total_claim_amount DESC;

-- 52. Which region has the highest number and value of claims?

SELECT
    b.region,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount,
    AVG(c.claim_amount) AS average_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN agents a
    ON p.agent_id = a.agent_id
JOIN branches b
    ON a.branch_id = b.branch_id
GROUP BY b.region
ORDER BY total_claim_amount DESC;

-- 53. Which agents have the highest total claim amount?

SELECT
    a.agent_id,
    a.agent_name,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount,
    AVG(c.claim_amount) AS average_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN agents a
    ON p.agent_id = a.agent_id
GROUP BY
    a.agent_id,
    a.agent_name
ORDER BY total_claim_amount DESC
LIMIT 10;

-- 54. Which pending claims have the highest claim amounts?

SELECT
    c.claim_id,
    c.policy_id,
    c.claim_amount,
    c.claim_date,
    p.agent_id,
    a.agent_name
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
JOIN agents a
    ON p.agent_id = a.agent_id
WHERE c.claim_status = 'Pending'
ORDER BY c.claim_amount DESC
LIMIT 10;

-- 55. What is the claim exposure by policy status?

SELECT
    p.policy_status,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_claim_amount,
    AVG(c.claim_amount) AS average_claim_amount
FROM claims c
JOIN policies p
    ON c.policy_id = p.policy_id
GROUP BY p.policy_status
ORDER BY total_claim_amount DESC;

-- 56. What percentage of policies in each status have claims?

SELECT
    p.policy_status,
    COUNT(DISTINCT p.policy_id) AS total_policies,
    COUNT(DISTINCT c.policy_id) AS policies_with_claims,
    ROUND(
        100.0 * COUNT(DISTINCT c.policy_id)
        / COUNT(DISTINCT p.policy_id),
        2
    ) AS claim_rate
FROM policies p
LEFT JOIN claims c
    ON p.policy_id = c.policy_id
GROUP BY p.policy_status
ORDER BY claim_rate DESC;

-- 57. What is the distribution of payments by payment status?

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    SUM(payment_amount) AS total_payment_amount,
    AVG(payment_amount) AS average_payment_amount
FROM payments
GROUP BY payment_status
ORDER BY total_payment_amount DESC;

-- 58. What percentage of payment transactions were successfully paid?

SELECT
    COUNT(*) AS total_payments,
    SUM(
        CASE
            WHEN payment_status = 'Paid'
            THEN 1
            ELSE 0
        END
    ) AS paid_payments,
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN payment_status = 'Paid'
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS payment_success_rate
FROM payments;

-- 59. How does payment activity change month by month?

DESCRIBE payments;

SELECT
    DATE_FORMAT(payment_date, '%Y-%m') AS payment_month,
    COUNT(*) AS total_payments,
    SUM(payment_amount) AS total_payment_amount
FROM payments
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY payment_month;

SELECT
    (SELECT COUNT(*) FROM customers) AS total_customers,

    (SELECT COUNT(*) FROM agents) AS total_agents,

    (SELECT COUNT(*) FROM policies) AS total_policies,

    (SELECT SUM(premium_amount) FROM policies) AS total_premium,

    (SELECT COUNT(*)
     FROM policies
     WHERE policy_status = 'Active') AS active_policies,

    (SELECT SUM(actual_commission)
     FROM commissions) AS total_actual_commission,

    (SELECT SUM(expected_commission)
     FROM commissions) AS total_expected_commission,

    (SELECT COUNT(*)
     FROM claims) AS total_claims,

    (SELECT SUM(claim_amount)
     FROM claims) AS total_claim_amount,

    (SELECT COUNT(*)
     FROM payments) AS total_payments,

    (SELECT SUM(payment_amount)
     FROM payments
     WHERE payment_status = 'Paid') AS total_paid_amount;
     
     SELECT USER();
     
     SELECT DATABASE();