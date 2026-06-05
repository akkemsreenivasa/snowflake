create or replace  database ecommerce_db;
create or replace  schema ecommerce_db.ecommerce_sch;
use ecommerce_db.ecommerce_sch; 

CREATE OR REPLACE TABLE staging_orders (
order_id INT,
customer_id INT,
product_id INT,
order_date DATE,
amount NUMBER,
status STRING
);
select * from staging_orders;

CREATE or Replace STORAGE INTEGRATION my_s3_integration
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER = 'S3'
ENABLED = TRUE
STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::693333082096:role/snowflakede_s3_ecommerce_project'
STORAGE_ALLOWED_LOCATIONS = ('s3://snowflakede-s3-ecommerce-project/');
                            

DESC STORAGE INTEGRATION my_s3_integration;

drop stage my_s3_stage;
CREATE or Replace STAGE my_s3_stage
STORAGE_INTEGRATION = my_s3_integration
URL = 's3://snowflakede-s3-ecommerce-project/'
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1);

LIST @my_s3_stage;

COPY INTO staging_orders
FROM @my_s3_stage
FILE_FORMAT = (TYPE = 'CSV' FIELD_DELIMITER=',' SKIP_HEADER=1);

SELECT * FROM staging_orders;

CREATE OR REPLACE TABLE bronze_orders AS
SELECT *
FROM staging_orders;

drop table staging_orders;

SELECT * FROM bronze_orders;

CREATE OR REPLACE TABLE silver_orders AS
SELECT
order_id,
customer_id,
product_id,
order_date,
amount,
status
FROM bronze_orders
WHERE status = 'completed';

CREATE OR REPLACE TABLE gold_sales_summary AS
SELECT
order_date,
SUM(amount) AS total_sales,
COUNT(order_id) AS total_orders
FROM silver_orders
GROUP BY order_date;

select * from  gold_sales_summary;

drop table  bronze_orders;
drop table  silver_orders;
drop table  gold_sales_summary;

select * from  staging_orders;
select * from  bronze_orders;
select * from  silver_orders;
select * from  gold_sales_summary;
