-- create di db hr_db

CREATE SCHEMA IF NOT EXISTS quiz;

-- Regions
CREATE TABLE quiz.regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(25)
);

-- Countries
CREATE TABLE quiz.countries (
    country_id CHAR(2) PRIMARY KEY,
    country_name VARCHAR(40),
    region_id INTEGER NOT NULL,
    CONSTRAINT fk_countries_region FOREIGN KEY (region_id) 
        REFERENCES quiz.regions (region_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Locations
CREATE TABLE quiz.locations (
    location_id SERIAL PRIMARY KEY,
    street_address VARCHAR(40),
    postal_code VARCHAR(12),
    city VARCHAR(30) NOT NULL,
    state_province VARCHAR(25),
    country_id CHAR(2) NOT NULL,
    CONSTRAINT fk_locations_country FOREIGN KEY (country_id) 
        REFERENCES quiz.countries (country_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Departments
CREATE TABLE quiz.departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(30) NOT NULL,
    location_id INTEGER,
    CONSTRAINT fk_departments_location FOREIGN KEY (location_id) 
        REFERENCES quiz.locations (location_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Jobs
CREATE TABLE quiz.jobs (
    job_id SERIAL PRIMARY KEY,
    job_title VARCHAR(35) NOT NULL,
    min_salary NUMERIC(8, 2),
    max_salary NUMERIC(8, 2)
);

-- Fungsi generik: auto-update kolom updated_at tiap kali row di-UPDATE.
-- Dipakai lewat trigger di tabel yang punya kolom updated_at (employees, employee_bank_accounts).
CREATE OR REPLACE FUNCTION quiz.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

drop table quiz.employees;

-- Employees
CREATE TABLE quiz.employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(20),
    last_name VARCHAR(25) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    hire_date DATE NOT NULL,
    job_id INTEGER NOT NULL,
    salary NUMERIC(8, 2) NOT NULL,
    manager_id INTEGER,
    department_id INTEGER,
    -- status kepegawaian, wajib dicek sebelum generate payroll_runs
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    -- 'ACTIVE' | 'ON_LEAVE' | 'SUSPENDED' | 'RESIGNED' | 'TERMINATED'
    employment_type VARCHAR(20) NOT NULL DEFAULT 'PERMANENT',
    -- 'PERMANENT' | 'CONTRACT' | 'INTERN' | 'PROBATION'
    termination_date DATE, -- tanggal resign/berhenti, untuk prorate gaji terakhir
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_quiz_employees_email UNIQUE (email),
    CONSTRAINT ck_quiz_employees_salary CHECK (salary > 0),
    CONSTRAINT ck_quiz_employees_status CHECK (
        employment_status IN (
            'ACTIVE',
            'ON_LEAVE',
            'SUSPENDED',
            'RESIGNED',
            'TERMINATED'
        )
    ),
    CONSTRAINT ck_quiz_employees_type CHECK (
        employment_type IN ('PERMANENT', 'CONTRACT', 'INTERN', 'PROBATION')
    ),
    CONSTRAINT ck_quiz_employees_termination_date CHECK (
        termination_date IS NULL
        OR termination_date >= hire_date
    ),
    -- (RESTRICT/SET NULL), manager jangan cascade-hapus bawahan
    CONSTRAINT fk_quiz_employees_job FOREIGN KEY (job_id)
        REFERENCES quiz.jobs (job_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_quiz_employees_dept FOREIGN KEY (department_id)
        REFERENCES quiz.departments (department_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_quiz_employees_manager FOREIGN KEY (manager_id)
        REFERENCES quiz.employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TRIGGER trg_employees_set_updated_at
    BEFORE UPDATE ON quiz.employees
    FOR EACH ROW
    EXECUTE FUNCTION quiz.set_updated_at();


CREATE INDEX idx_quiz_employees_dept_status ON quiz.employees (department_id, employment_status, employee_id);


CREATE TABLE quiz.employee_bank_accounts (
    bank_account_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    bank_name VARCHAR(50) NOT NULL,
    bank_code VARCHAR(10), 
    account_number VARCHAR(34) NOT NULL, -- 34 char cukup utk nomor rekening bank
    account_holder_name VARCHAR(100) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT true,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_quiz_employee_bank_accounts_employee FOREIGN KEY (employee_id)
        REFERENCES quiz.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);


CREATE UNIQUE INDEX uq_quiz_employee_bank_accounts_one_primary
    ON quiz.employee_bank_accounts (employee_id)
    WHERE is_primary = true;

CREATE TRIGGER trg_quiz_employee_bank_accounts_set_updated_at
    BEFORE UPDATE ON quiz.employee_bank_accounts
    FOR EACH ROW
    EXECUTE FUNCTION quiz.set_updated_at();

-- Dependents
CREATE TABLE quiz.dependents (
    dependent_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    relationship VARCHAR(25) NOT NULL,
    employee_id INTEGER NOT NULL,
    CONSTRAINT fk_quiz_dependents_emp FOREIGN KEY (employee_id) 
        REFERENCES quiz.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);
