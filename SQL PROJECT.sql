create database employees;
use employees;
-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

select * from JobDepartment;

select * from SalaryBonus;

select * from Employee;

select * from Qualification;

select * from Leaves;

select * from Payroll;

-- Analysis Questions
-- EMPLOYEE INSIGHTS
-- 1. How many unique employees are currently in the system?
select count(distinct emp_ID) as unique_employees 
from employee;

-- 2. Which departments have the highest number of employees?
select JobDept,count(JobDept) as employee_count
from jobdepartment
join employee
on jobdepartment.job_id = employee.job_id
group by jobdepartment.JobDept 
order by employee_count
desc;

-- 3. What is the average salary per department?
select jobdepartment.JobDept,avg(salarybonus.Amount) as avg_salary
from employee
join jobdepartment
on employee.job_id=jobdepartment.job_id
join salarybonus
on jobdepartment.job_id=salarybonus.job_id
group by jobdepartment.jobdept
order by avg_salary
desc;

-- 4. Who are the top 5 highest-paid employees?
select employee.emp_id,employee.firstname,employee.lastname,
employee.job_id,jobdepartment.jobdept, salarybonus.amount + IFNULL(salarybonus.bonus, 0) AS total_pay
from employee
join jobdepartment
on employee.job_id=jobdepartment.job_id
join salarybonus
on jobdepartment.job_id=salarybonus.job_id
order by total_pay desc
limit 5;

-- 5. What is the total salary expenditure across the company?
select SUM(salarybonus.amount + IFNULL(salarybonus.bonus, 0)) as total_expenditure
from Employee
join JobDepartment
on Employee.Job_ID = JobDepartment.Job_ID
join SalaryBonus
on JobDepartment.Job_ID = SalaryBonus.Job_ID;


-- JOB ROLE AND DEPARTMENT ANALYSIS
-- 1. How many different job roles exist in each department?
select jobdept,count(distinct name) as roles_count from jobdepartment 
group by jobdept order by roles_count desc;

-- 2. What is the average salary range per department?
select jobdepartment.jobdept, avg(salarybonus.amount) as avg_salary
from jobdepartment
join salarybonus
on jobdepartment.job_id=salarybonus.job_id
group by jobdepartment.jobdept
order by avg_salary
desc;

-- 3. Which job roles offer the highest salary?
select jobdepartment.name as job_role,jobdepartment.jobdept, salarybonus.amount as base_salary, salarybonus.bonus
from jobdepartment
join salarybonus
on jobdepartment.job_id=salarybonus.job_id
order by salarybonus.amount + IFNULL(salarybonus.bonus, 0) 
desc limit 5;

-- 4. Which departments have the highest total salary allocation?
select jobdepartment.jobdept, sum(salarybonus.amount+ ifnull(salarybonus.bonus,0)) as total_salary_allocation
from jobdepartment
join salarybonus
on jobdepartment.job_id=salarybonus.job_id
group by jobdepartment.jobdept
order by total_salary_allocation
desc limit 5;


-- QUALIFICATION AND SKILLS ANALYSIS
-- 1. How many employees have at least one qualification listed?
select count(emp_id) as employees_having_qualification from qualification;

-- 2. Which positions require the most qualifications?
select position,count(qualid) as total_qualifications from qualification 
group by position 
order by total_qualifications
desc;

-- 3. Which employees have the highest number of qualifications?
select employee.emp_id,employee.firstname,employee.lastname, count(qualification.qualid) as total_qualifications
from employee
join qualification
on employee.emp_id=qualification.emp_id
group by employee.emp_id,employee.firstname,employee.lastname
order by total_qualifications desc;


-- LEAVE AND ABSENCE PATTERNS
-- 1. Which year had the most employees taking leaves?
select year(date),count(year(date)) as total_emp_leaves 
from leaves 
group by year(date) 
order by total_emp_leaves desc limit 1; 

-- 2. What is the average number of leave days taken by its employees per department?
select jobdepartment.jobdept, avg(leave_count) as avg_leave_days
from (select employee.emp_ID, count(leaves.leave_ID) as leave_count
from Employee 
left join Leaves  
on employee.emp_ID = leaves.emp_ID
group by employee.emp_ID
) emp_leave
join Employee
on emp_leave.emp_ID = employee.emp_ID
join JobDepartment
on employee.Job_ID = JobDepartment.Job_ID
group by JobDepartment.jobdept
order by avg_leave_days desc;

-- 3. Which employees have taken the most leaves?
select employee.emp_id, employee.firstname, employee.lastname,count(leaves.leave_id) as total_leaves 
from leaves 
join employee
on leaves.emp_id=employee.emp_id
group by employee.emp_id 
order by total_leaves desc limit 5;

-- 4. What is the total number of leave days taken company-wide?
select count(*) as total_leave_days from leaves;

-- 5. How do leave days correlate with payroll amounts?
select employee.emp_ID, employee.firstname, employee.lastname,
count(leaves.leave_ID) as total_leaves,
sum(payroll.total_amount) as total_pay
from Employee 
left join Leaves
on employee.emp_ID = leaves.emp_ID
left join Payroll
on employee.emp_ID = payroll.emp_ID
group by employee.emp_ID, employee.firstname, employee.lastname
order by total_leaves desc;

-- PAYROLL AND COMPENSATION ANALYSIS
-- 1. What is the total monthly payroll processed?
select year(date) as year, month(date) AS month,
sum(total_amount) as monthly_payroll
from Payroll
group by year(date), month(date)
order by year desc, month desc;

-- 2. What is the average bonus given per department?
select jobdepartment.jobdept, avg(salarybonus.bonus) as avg_bonus 
from jobdepartment
join salarybonus 
on jobdepartment.job_id=salarybonus.job_id
group by jobdepartment.jobdept
order by avg_bonus
desc;

-- 3. Which department receives the highest total bonuses?
select jobdepartment.jobdept, sum(salarybonus.bonus) as highest_bonus
from jobdepartment
join salarybonus 
on jobdepartment.job_id=salarybonus.job_id
group by jobdepartment.jobdept
order by highest_bonus
desc limit 1;

-- 4. What is the average value of total_amount after considering leave deductions?
select avg(total_amount) as avg_net_pay
from Payroll;