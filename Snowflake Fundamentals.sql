create database sample_db;
create schema sample_db.sample_schema;

CREATE DATABASE raw_db;
CREATE SCHEMA raw_db.raw_schema;

use raw_db.raw_schema;

CREATE TABLE Customers (
    CustomerID INT,
    FirstName STRING,
    LastName STRING,
    Email STRING,
    CreatedDate DATE
);

INSERT INTO raw_db.raw_schema.Customers (CustomerID, FirstName, LastName, Email, CreatedDate) VALUES
(1, 'John', 'Doe', 'john.doe@dataengineerspoint.com', '2023-01-01'),
(2, 'Jane', 'Smith', 'jane.smith@dataengineerspoint.com', '2023-02-01');

select * from customers;

SELECT COUNT(*) FROM Customers;
