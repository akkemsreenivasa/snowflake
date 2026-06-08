Create database raw_db; 
create schema raw_db.raw_schema; 
use raw_db.raw_schema; 

CREATE OR REPLACE WAREHOUSE MY_WAREHOUSE1 
 WITH 
 WAREHOUSE_SIZE = 'X-SMALL' 
 AUTO_SUSPEND = 120 
 AUTO_RESUME = TRUE 
 INITIALLY_SUSPENDED = TRUE; 
show databases; 
show tables; 

DROP WAREHOUSE MY_WAREHOUSE1; 
DROP WAREHOUSE MY_WAREHOUSE2; 

-- Time Travel 
use raw_db.raw_schema; 
drop table emp; 
Create or Replace table emp(ID int, name varchar); 

insert into emp values(1,'Rohith Sharma'); 
insert into emp values(2,'Virat Kohli'); 
select * from emp; 

-- Method1 : Offset 
delete from emp where ID = 2; 
select * from emp; 

drop table emp2; 
create table emp2 like emp 
insert into emp2 
select * from emp; 
select * from emp at (offset => -60*1); 
select * from emp2; 

-- Method2 : Timestamp 
drop table emp; 
Create or Replace table emp(ID int, name varchar); 
insert into emp values(1,'badri'); 
insert into emp values(2,'vasu'); 
delete from emp where ID = 2; 
select * from emp; 
drop table emp2; 
create or replace table emp2 like emp; 
select * from emp2; 
insert into emp2 
select * from emp at (timestamp => dateadd(minutes, -1, current_timestamp)); 
select * from emp2; 

-- Method3 : QueryID 
drop table emp; 
Create or Replace table emp(ID int, name varchar); 
insert into emp values(1,'badri'); 
insert into emp values(2,'vasu'); 
select * from emp; 
delete from emp where ID = 2; 
select * from emp; 
create or replace table emp2 like emp; 
select * from emp2; 
insert into emp2 
select * from emp before (statement => '01c4847f-000d-b942-0000-5cd1000343a2'); 
select * from emp2; 

drop table emp2; 
select * from emp2; 
undrop table emp2; 
select * from emp2; 

-- Types of Tables in Snowflake 
CREATE TABLE sales_data ( 
 order_id INT, 
 customer_name STRING, 
 order_date DATE, 
 total_amount FLOAT 
); 

INSERT INTO sales_data (order_id, customer_name, order_date, total_amount) VALUES (1, 'Alice Johnson', '2027-11-01', 250.75), (2, 'Bob Smith', '2027-11-02', 430.50), (3, 'Catherine Lee', '2027-11-03', 150.25); 

select * from sales_data; 

CREATE TEMPORARY TABLE temp_sales_summary AS 
SELECT customer_name, SUM(total_amount) AS total_spent 
FROM sales_data 
GROUP BY customer_name; 

INSERT INTO temp_sales_summary (customer_name, total_spent) 
VALUES 
 ('Alice Johnson', 500.75), 
 ('Bob Smith', 300.00), 
 ('Catherine Lee', 200.50); 
use raw_db.raw_schema; 
select * from temp_sales_summary; 

CREATE TRANSIENT TABLE staging_data ( 
 product_id INT, 
 product_name STRING, 
 price FLOAT 
); 
INSERT INTO staging_data (product_id, product_name, price) VALUES (101, 'Laptop', 1200.99), (102, 'Smartphone', 799.49), (103, 'Headphones', 199.99); 
select * from staging_data; 

use raw_db.raw_schema; 
create or replace table emp1(empno int,ename string,sal float,gender string,dno int); 
create or replace table emp2(empno int,ename string,sal float,gender string,dno int); 
create or replace table emp3(empno int,ename string,sal float,gender string,dno int); 

-- External Stages 
CREATE or Replace STORAGE INTEGRATION my_s3_integration 
TYPE = EXTERNAL_STAGE 
STORAGE_PROVIDER = 'S3' 
ENABLED = TRUE 
STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::769429582130:role/snowflake-aws-s3-v12-role' 
STORAGE_ALLOWED_LOCATIONS = ('s3://snowflake-s3-v12/'); 

DESC STORAGE INTEGRATION my_s3_integration; 

CREATE or Replace STAGE my_s3_stage 
STORAGE_INTEGRATION = my_s3_integration 
URL = 's3://snowflake-s3-v12/' 
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1); 

LIST @my_s3_stage; 

drop table emp4; 
create table emp4(empno int,ename string,sal float,gender string,dno int); 
select * from emp4; 

COPY INTO emp4 
FROM @my_s3_stage 
FILE_FORMAT = (TYPE = 'CSV' FIELD_DELIMITER=',' SKIP_HEADER=1); 

select * from emp4; 

-- Snowpipe 
CREATE or Replace STORAGE INTEGRATION my_s3_snowpipe_integration 
TYPE = EXTERNAL_STAGE 
STORAGE_PROVIDER = 'S3' 
ENABLED = TRUE 
STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::769429582130:role/snowflake-snowpipe-aws-s3-v12-role' 
STORAGE_ALLOWED_LOCATIONS = ('s3://snowflake-snowpipe-aws-s3-v12/'); 

DESC STORAGE INTEGRATION my_s3_snowpipe_integration; 

CREATE or replace STAGE my_s3_snowpipe_stage 
STORAGE_INTEGRATION = my_s3_snowpipe_integration 
URL = 's3://snowflake-snowpipe-aws-s3-v12/' 
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1); 

LIST @my_s3_snowpipe_stage; 

use raw_db.raw_schema; 
drop table emp5; 
create table emp5(empno int,ename string,sal float,gender string,dno int); 
select * from emp5; 

COPY INTO emp5 
FROM @my_s3_snowpipe_stage 
FILE_FORMAT = (TYPE = 'CSV' FIELD_DELIMITER=',' SKIP_HEADER=1); 

select * from emp5; 

CREATE OR REPLACE PIPE emp5_pipe 
AUTO_INGEST = TRUE 
AS 
COPY INTO emp5 
FROM @my_s3_snowpipe_stage 
FILE_FORMAT = (TYPE = 'CSV' FIELD_DELIMITER = ',' SKIP_HEADER = 1); 

DESC PIPE emp5_pipe; 

select * from emp5; 

-- Zero Copy Cloning Technique 
CREATE DATABASE SAMPLE_DB; 
CREATE SCHEMA SAMPLE_SC; 
use SAMPLE_DB.SAMPLE_SC; 
CREATE TABLE SAMPLE_TABLE(ID INT PRIMARY KEY); 
INSERT INTO SAMPLE_TABLE VALUES(1),(2),(3),(4); 
SELECT * FROM SAMPLE_TABLE; 
DESC TABLE SAMPLE_TABLE; 

 -- CTAS 
 CREATE TABLE SAMPLE_TABLE_CTAS AS SELECT * FROM SAMPLE_TABLE; 
 SELECT * FROM SAMPLE_TABLE_CTAS; 
 DESC TABLE SAMPLE_TABLE_CTAS; 
-- CTAS => TABLE DEFINATION + DATA + NO CONSTRAINTS + STORAGE 

-- LIKE 
CREATE TABLE SAMPLE_TABLE_LIKE LIKE SAMPLE_TABLE; 
SELECT * FROM SAMPLE_TABLE_LIKE; 
DESC TABLE SAMPLE_TABLE_LIKE; 
-- LIKE => TABLE DEFIANTION + NO DATA + CONSTRAINTS + NO STORAGE 

-- CLONE 
CREATE or Replace TABLE SAMPLE_TABLE_CLONE CLONE SAMPLE_TABLE; 
SELECT * FROM SAMPLE_TABLE_CLONE; 
DESC TABLE SAMPLE_TABLE_CLONE; 
-- CLONE => TABLE DEFIANTION + DATA + CONSTRAINTS + NO STORAGE 

-- Post Clone Operation 
SELECT * FROM SAMPLE_TABLE; 
INSERT INTO SAMPLE_TABLE VALUES(5); 
SELECT * FROM SAMPLE_TABLE; 

SELECT * FROM SAMPLE_TABLE_CLONE; 
INSERT INTO SAMPLE_TABLE_CLONE VALUES(6); 
SELECT * FROM SAMPLE_TABLE_CLONE; 

delete from SAMPLE_TABLE where id = 1; 

delete from SAMPLE_TABLE_CLONE where id = 2; 

-- Views in Snowflake
use raw_db.raw_schema;
CREATE OR REPLACE TABLE employees (
    id INT,
    name STRING,
    department STRING,
    salary DECIMAL(10,2)
);

INSERT INTO employees (id, name, department, salary) VALUES
    (1, 'John Doe', 'Engineering', 75000),
    (2, 'Jane Smith', 'Marketing', 65000),
    (3, 'Sam Brown', 'Engineering', 80000),
    (4, 'Sue Green', 'Sales', 70000);

CREATE or replace VIEW engineering_employees AS
SELECT id, name, salary
FROM employees
WHERE department = 'Engineering';

SELECT * FROM engineering_employees;

CREATE MATERIALIZED VIEW high_salary_employees AS
SELECT id, name, department, salary
FROM employees
WHERE salary > 70000;

SELECT * FROM high_salary_employees;

ALTER MATERIALIZED VIEW high_salary_employees RESUME;

SELECT * FROM high_salary_employees;

CREATE SECURE VIEW employee_names AS
SELECT name, department
FROM employees;

SELECT * FROM employee_names;

-- Procedures in Snowflake
use raw_db.raw_schema;
CREATE OR REPLACE TABLE customers (
    customer_id INT AUTOINCREMENT PRIMARY KEY,
    first_name STRING,
    last_name STRING,
    email STRING,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE PROCEDURE insert_customer(p_first_name STRING, p_last_name STRING, p_email STRING)
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    -- Insert a new record into the customers table
    INSERT INTO customers (first_name, last_name, email)
    VALUES (:p_first_name, :p_last_name, :p_email);

    RETURN 'Customer inserted successfully';
END;
$$;

CALL insert_customer('John', 'Doe', 'john.doe@gmail.com');
select * from customers;

CREATE OR REPLACE TABLE orders (
    order_id STRING PRIMARY KEY,
    product_id STRING,
    quantity INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE TABLE order_logs (
    log_id INT AUTOINCREMENT PRIMARY KEY,
    order_id STRING,
    log_message STRING,
    log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE PROCEDURE INSERT_ORDER_AND_LOG(P_ORDER_ID STRING,
                                      P_PRODUCT_ID STRING,
                                      P_QUANTITY INT)
RETURNS STRING
LANGUAGE SQL
AS 
$$
BEGIN

--INSERT INTO ORDERS TABLE
INSERT INTO ORDERS(ORDER_ID,PRODUCT_ID,QUANTITY)
VALUES(:P_ORDER_ID,:P_PRODUCT_ID,:P_QUANTITY);

--INSERT INTO ORDER_LOG TABLE
INSERT INTO ORDER_LOGS(ORDER_ID)
VALUES(:P_ORDER_ID);

RETURN 'Orderd and log inserted successfully';
end;
$$;

CALL INSERT_ORDER_AND_LOG('1234ASDF','JKL123',1);
CALL insert_order_and_log('ORD001', 'PROD001', 5);

select * from orders;
select * from order_logs;

-- Create a main transactions table:
CREATE OR REPLACE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    customer_id STRING,
    amount DECIMAL(10,2),
    transaction_date DATE
);
-- Create an archive_transactions table:
CREATE OR REPLACE TABLE archive_transactions (
    transaction_id INT PRIMARY KEY,
    customer_id STRING,
    amount DECIMAL(10,2),
    transaction_date DATE
);

INSERT INTO transactions (transaction_id, customer_id, amount, transaction_date) 
VALUES (1, 'CUST001', 100.50, '2023-01-01'),
       (2, 'CUST002', 250.75, '2022-12-15'),
       (3, 'CUST003', 300.25, '2023-05-10'),
       (4, 'CUST004', 150.00, '2022-11-20');

CREATE OR REPLACE PROCEDURE archive_old_transactions()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    -- Insert old transactions into the archive table
    INSERT INTO archive_transactions (transaction_id, customer_id, amount, transaction_date)
    SELECT transaction_id, customer_id, amount, transaction_date
    FROM transactions
    WHERE transaction_date <= DATEADD(MONTH, -6, CURRENT_DATE);

    -- Delete old transactions from the main table
    DELETE FROM transactions
    WHERE transaction_date <= DATEADD(MONTH, -6, CURRENT_DATE);

    RETURN 'Old transactions archived successfully';
END;
$$;

CALL archive_old_transactions();

-- Check the archive_transactions table:
SELECT * FROM archive_transactions;
-- Check the transactions table to confirm that old records are removed:
SELECT * FROM transactions;






