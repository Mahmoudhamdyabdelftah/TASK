CREATE DATABASE CompanyDB;
GO

USE CompanyDB;
GO

CREATE SCHEMA Sales;
GO

CREATE SEQUENCE Sales.emp_seq
    START WITH 1
    INCREMENT BY 1;
GO

CREATE TABLE Sales.employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    salary DECIMAL(10,2)
);
GO

ALTER TABLE Sales.employees ADD hire_date DATE;
GO

INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'John', 'Smith', 55000, '2020-03-15');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Jane', 'Sanders', 48000, '2020-07-01');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Sara', 'Salem', 62000, '2021-05-20');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Omar', 'Hoffman', 45000, '2022-02-10');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Mona', 'Adel', 40000, '2019-11-30');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Ahmed', 'Ali', 70000, '2023-01-05');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Laila', 'Sayed', 50000, '2020-09-12');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Karim', 'Freeman', 58000, NULL);
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Nour', 'Abbas', 52000, '2022-06-18');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'John', 'Taylor', 45000, '2021-08-25');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Hana', 'Mahmoud', 65000, '2020-12-01');
INSERT INTO Sales.employees VALUES (NEXT VALUE FOR Sales.emp_seq, 'Youssef', 'Saleh', 30000, NULL);
GO

-- Data Manipulation

SELECT * FROM Sales.employees;

SELECT first_name, last_name FROM Sales.employees;

SELECT first_name + ' ' + last_name AS full_name FROM Sales.employees;

SELECT AVG(salary) FROM Sales.employees;

SELECT * FROM Sales.employees WHERE salary > 50000;

SELECT * FROM Sales.employees WHERE YEAR(hire_date) = 2020;

SELECT * FROM Sales.employees WHERE last_name LIKE 'S%';

SELECT TOP 10 * FROM Sales.employees ORDER BY salary DESC;

SELECT * FROM Sales.employees WHERE salary BETWEEN 40000 AND 60000;

SELECT * FROM Sales.employees WHERE first_name LIKE '%man%' OR last_name LIKE '%man%';

SELECT * FROM Sales.employees WHERE hire_date IS NULL;

SELECT * FROM Sales.employees WHERE salary IN (40000, 45000, 50000);

SELECT * FROM Sales.employees WHERE hire_date BETWEEN '2020-01-01' AND '2021-01-01';

SELECT * FROM Sales.employees ORDER BY salary DESC;

SELECT TOP 5 * FROM Sales.employees ORDER BY last_name ASC;

SELECT * FROM Sales.employees WHERE salary > 55000 AND YEAR(hire_date) = 2020;

SELECT * FROM Sales.employees WHERE first_name = 'John' OR first_name = 'Jane';

SELECT * FROM Sales.employees WHERE salary <= 55000 AND hire_date > '2022-01-01';

SELECT * FROM Sales.employees WHERE salary > (SELECT AVG(salary) FROM Sales.employees);

SELECT * FROM Sales.employees ORDER BY salary DESC OFFSET 2 ROWS FETCH NEXT 5 ROWS ONLY;

SELECT * FROM Sales.employees WHERE hire_date > '2021-01-01' ORDER BY first_name;

SELECT * FROM Sales.employees WHERE salary > 50000 AND last_name NOT LIKE 'A%';

SELECT * FROM Sales.employees WHERE salary IS NOT NULL;

SELECT * FROM Sales.employees WHERE (first_name LIKE '%e%' OR first_name LIKE '%i%') AND salary > 45000;
GO

-- Joins

CREATE TABLE Sales.departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50),
    manager_id INT FOREIGN KEY REFERENCES Sales.employees(employee_id)
);
GO

INSERT INTO Sales.departments VALUES (1, 'Sales', 3);
INSERT INTO Sales.departments VALUES (2, 'HR', 6);
INSERT INTO Sales.departments VALUES (3, 'IT', 7);
INSERT INTO Sales.departments VALUES (4, 'Marketing', NULL);
GO

ALTER TABLE Sales.employees ADD department_id INT FOREIGN KEY REFERENCES Sales.departments(department_id);
GO

UPDATE Sales.employees SET department_id = 1 WHERE employee_id IN (1, 2, 3);
UPDATE Sales.employees SET department_id = 2 WHERE employee_id IN (4, 5, 6);
UPDATE Sales.employees SET department_id = 3 WHERE employee_id IN (7, 8, 9);
GO

SELECT e.first_name, e.last_name, d.department_name
FROM Sales.employees e
INNER JOIN Sales.departments d ON e.department_id = d.department_id;

SELECT e.first_name, e.last_name
FROM Sales.employees e
LEFT JOIN Sales.departments d ON e.department_id = d.department_id
WHERE d.department_id IS NULL;

SELECT d.department_name, COUNT(e.employee_id) AS employee_count
FROM Sales.departments d
LEFT JOIN Sales.employees e ON d.department_id = e.department_id
GROUP BY d.department_name;

SELECT d.department_name, MAX(e.salary) AS highest_salary
FROM Sales.departments d
JOIN Sales.employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
GO

-- Part 1

CREATE TABLE dbo.Employees (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Salary DECIMAL(10,2)
);
GO

CREATE PROCEDURE GetAllEmployees
AS
SELECT * FROM dbo.Employees;
GO

CREATE PROCEDURE GetHighSalaryEmployees @MinSalary DECIMAL(10,2)
AS
SELECT * FROM dbo.Employees WHERE Salary > @MinSalary;
GO

CREATE PROCEDURE AddEmployee @FirstName VARCHAR(50), @LastName VARCHAR(50), @Salary DECIMAL(10,2)
AS
INSERT INTO dbo.Employees (FirstName, LastName, Salary)
VALUES (@FirstName, @LastName, @Salary);
GO

-- Part 2

CREATE TABLE dbo.EmployeeLog (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT,
    Action VARCHAR(50),
    ActionDate DATETIME
);
GO

CREATE TRIGGER trg_AddEmployee
ON dbo.Employees
AFTER INSERT
AS
INSERT INTO dbo.EmployeeLog (EmployeeId, Action, ActionDate)
SELECT Id, 'Insert', GETDATE() FROM inserted;
GO

EXEC AddEmployee 'Ali', 'Hassan', 50000;
EXEC AddEmployee 'Mona', 'Said', 60000;

EXEC GetAllEmployees;
EXEC GetHighSalaryEmployees 55000;

SELECT * FROM dbo.EmployeeLog;
GO

/*
1- Delete vs Truncate
Delete removes rows one by one and we can use WHERE.
Truncate removes all rows at once, it is faster and it resets the identity.
Delete fires triggers but truncate does not.

2- Transaction Log Backup
It is a backup of the transaction log. We use it to restore the database
to a specific point in time.

3- Database Job
A job is a task that runs automatically on a schedule using SQL Server Agent,
for example taking a backup every night.
*/
