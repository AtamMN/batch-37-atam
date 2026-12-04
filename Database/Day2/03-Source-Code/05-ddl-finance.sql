-- create di db payroll_db
-- ============================================================================
-- SECTION 3: SCHEMA FINANCE
-- ============================================================================
-- Attendances
CREATE SCHEMA IF NOT EXISTS saga;

CREATE TABLE
    finance.attendances (
        attendance_id SERIAL PRIMARY KEY,
        employee_id INTEGER NOT NULL,
        attendance_date DATE NOT NULL,
        check_in TIMESTAMP,
        check_out TIMESTAMP,
        status VARCHAR(20), -- 'Present', 'Sick', 'Leave', 'Alpha'
        notes VARCHAR(255),
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_attendance_emp FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id) ON DELETE CASCADE,
        CONSTRAINT uq_emp_date UNIQUE (employee_id, attendance_date)
    );

CREATE INDEX idx_attendances_employee ON finance.attendances (employee_id);

-- Overtime
CREATE TABLE
    finance.overtime (
        overtime_id SERIAL PRIMARY KEY,
        employee_id INTEGER NOT NULL,
        overtime_date DATE NOT NULL,
        hours NUMERIC(4, 2) NOT NULL CHECK (hours > 0),
        reason VARCHAR(255),
        status VARCHAR(20) DEFAULT 'Pending', -- 'Pending', 'Approved', 'Rejected'
        approved_by INTEGER,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_overtime_emp FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id) ON DELETE CASCADE,
        CONSTRAINT fk_overtime_mgr FOREIGN KEY (approved_by) REFERENCES hr.employees (employee_id) ON DELETE SET NULL
    );

CREATE INDEX idx_overtime_employee ON finance.overtime (employee_id);

CREATE INDEX idx_overtime_approver ON finance.overtime (approved_by);

-- Business Trip
CREATE TABLE
    finance.business_trip (
        trip_id SERIAL PRIMARY KEY,
        employee_id INTEGER NOT NULL,
        destination VARCHAR(100) NOT NULL,
        start_date DATE NOT NULL,
        end_date DATE NOT NULL,
        purpose VARCHAR(255),
        total_budget NUMERIC(12, 2),
        status VARCHAR(20) DEFAULT 'Planned', -- 'Planned', 'Ongoing', 'Completed'
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_trip_emp FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id) ON DELETE CASCADE,
        CONSTRAINT ck_trip_dates CHECK (end_date >= start_date)
    );

CREATE INDEX idx_trip_employee ON finance.business_trip (employee_id);

-- Payroll Runs
CREATE TABLE
    finance.payroll_runs (
        run_id UUID DEFAULT gen_random_uuid () NOT NULL,
        run_code VARCHAR(30) NOT NULL,
        period_month SMALLINT NOT NULL,
        period_year INTEGER NOT NULL,
        description VARCHAR(255),
        department_id INTEGER, -- null = semua department
        run_type VARCHAR(20) DEFAULT 'REGULAR' NOT NULL,
        -- 'REGULAR' | 'THR' | 'BONUS' | 'CORRECTION'
        status VARCHAR(20) DEFAULT 'DRAFT' NOT NULL,
        -- 'DRAFT' | 'PROCESSING' | 'REVIEW' | 'APPROVED' | 'PAID' | 'PAID_WITH_EXCEPTION' | 'CANCELLED'
        -- 'PAID_WITH_EXCEPTION': batch transfer bank PARTIALLY_COMPLETED, ada
        -- karyawan yang gagal transfer dan butuh tindak lanjut manual
        total_employees INTEGER DEFAULT 0,
        total_gross NUMERIC(18, 2) DEFAULT 0,
        total_deduction NUMERIC(18, 2) DEFAULT 0,
        total_net NUMERIC(18, 2) DEFAULT 0,
        total_paid INTEGER DEFAULT 0,
        saga_id UUID,
        started_at TIMESTAMP,
        completed_at TIMESTAMP,
        approved_at TIMESTAMP,
        paid_at TIMESTAMP,
        generated_by INTEGER NOT NULL,
        approved_by INTEGER,
        cancelled_by INTEGER,
        cancel_reason TEXT,
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        CONSTRAINT pk_payroll_runs PRIMARY KEY (run_id),
        CONSTRAINT uq_payroll_run_code UNIQUE (run_code),
        CONSTRAINT uq_payroll_run_period UNIQUE (
            period_month,
            period_year,
            run_type,
            department_id
        ),
        CONSTRAINT fk_pr_department FOREIGN KEY (department_id) REFERENCES hr.departments (department_id) ON DELETE SET NULL,
        CONSTRAINT fk_pr_generated_by FOREIGN KEY (generated_by) REFERENCES hr.employees (employee_id),
        CONSTRAINT fk_pr_approved_by FOREIGN KEY (approved_by) REFERENCES hr.employees (employee_id),
        -- FIX: FK saga_id sebelumnya cuma komentar, sekarang jadi constraint asli
        CONSTRAINT fk_pr_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances (saga_id) ON DELETE SET NULL,
        CONSTRAINT ck_pr_status CHECK (
            status IN (
                'DRAFT',
                'PROCESSING',
                'REVIEW',
                'APPROVED',
                'PAID',
                'PAID_WITH_EXCEPTION',
                'CANCELLED'
            )
        ),
        CONSTRAINT ck_pr_type CHECK (
            run_type IN ('REGULAR', 'THR', 'BONUS', 'CORRECTION')
        ),
        CONSTRAINT ck_pr_month CHECK (period_month BETWEEN 1 AND 12)
    );

COMMENT ON TABLE finance.payroll_runs IS 'Parent table satu periode payroll — satu record per bulan per tipe per department';

COMMENT ON COLUMN finance.payroll_runs.run_type IS 'REGULAR=bulanan, THR=hari raya, BONUS=tahunan, CORRECTION=koreksi';

COMMENT ON COLUMN finance.payroll_runs.department_id IS 'NULL = generate semua department sekaligus';

COMMENT ON COLUMN finance.payroll_runs.saga_id IS 'Link ke saga_instances untuk tracking workflow generate payroll';

CREATE INDEX idx_payroll_runs_period ON finance.payroll_runs (period_year, period_month);

CREATE INDEX idx_payroll_runs_status ON finance.payroll_runs (status);

CREATE INDEX idx_payroll_runs_saga ON finance.payroll_runs (saga_id);

CREATE INDEX idx_payroll_runs_dept ON finance.payroll_runs (department_id);

-- Payroll History
CREATE TABLE
    finance.payroll_history (
        payroll_id SERIAL PRIMARY KEY,
        employee_id INTEGER NOT NULL,
        run_id UUID, -- langsung dibuat di sini (fix: tidak perlu ALTER terpisah lagi)
        period_month SMALLINT NOT NULL,
        period_year INTEGER NOT NULL,
        base_salary NUMERIC(12, 2) NOT NULL,
        total_allowance NUMERIC(12, 2) DEFAULT 0,
        total_deduction NUMERIC(12, 2) DEFAULT 0,
        net_salary NUMERIC(12, 2) NOT NULL,
        payment_date DATE,
        status VARCHAR(20) DEFAULT 'Draft', -- 'Draft', 'Paid', 'Failed', 'Cancelled'
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_payroll_emp FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id) ON DELETE CASCADE,
        CONSTRAINT fk_ph_run FOREIGN KEY (run_id) REFERENCES finance.payroll_runs (run_id) ON DELETE SET NULL,
        CONSTRAINT uq_payroll_period UNIQUE (employee_id, period_month, period_year),
        -- FIX: status sebelumnya tanpa CHECK, dan belum mengakomodasi 'Failed'
        CONSTRAINT ck_ph_status CHECK (
            status IN ('Draft', 'Paid', 'Failed', 'Cancelled')
        )
    );

CREATE INDEX idx_payroll_history_run ON finance.payroll_history (run_id);

CREATE INDEX idx_payroll_history_employee ON finance.payroll_history (employee_id);

COMMENT ON COLUMN finance.payroll_history.run_id IS 'FK ke payroll_runs — tahu slip ini bagian dari run mana';

-- Payroll Details
CREATE TABLE
    finance.payroll_details (
        detail_id SERIAL PRIMARY KEY,
        payroll_id INTEGER NOT NULL,
        component_name VARCHAR(100) NOT NULL,
        amount NUMERIC(12, 2) NOT NULL,
        component_type VARCHAR(20) NOT NULL, -- 'Earning' atau 'Deduction'
        description VARCHAR(255),
        CONSTRAINT fk_detail_payroll FOREIGN KEY (payroll_id) REFERENCES finance.payroll_history (payroll_id) ON DELETE CASCADE,
        CONSTRAINT ck_pd_component_type CHECK (component_type IN ('Earning', 'Deduction'))
    );

CREATE INDEX idx_payroll_details_payroll ON finance.payroll_details (payroll_id);

-- ----------------------------------------------------------------------------
-- 3a. EMPLOYEE_BANK_ACCOUNTS
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.employee_bank_accounts (
        account_id SERIAL PRIMARY KEY,
        employee_id INTEGER NOT NULL,
        bank_code VARCHAR(10) NOT NULL,
        bank_name VARCHAR(100),
        account_no VARCHAR(34) NOT NULL,
        account_name VARCHAR(150) NOT NULL,
        is_primary BOOLEAN NOT NULL DEFAULT TRUE,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        verified_at TIMESTAMP,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_eba_employee FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id) ON DELETE CASCADE
    );

CREATE UNIQUE INDEX uq_employee_primary_account ON finance.employee_bank_accounts (employee_id)
WHERE
    is_primary
    AND is_active;

CREATE INDEX idx_eba_employee ON finance.employee_bank_accounts (employee_id);

-- ----------------------------------------------------------------------------
-- 3b. COMPANY_DISBURSEMENT_ACCOUNTS
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.company_disbursement_accounts (
        account_id SERIAL PRIMARY KEY,
        department_id INTEGER,
        bank_code VARCHAR(10) NOT NULL,
        account_no VARCHAR(34) NOT NULL,
        account_name VARCHAR(150) NOT NULL,
        is_default BOOLEAN NOT NULL DEFAULT FALSE,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_cda_department FOREIGN KEY (department_id) REFERENCES hr.departments (department_id) ON DELETE SET NULL
    );

CREATE UNIQUE INDEX uq_company_default_account ON finance.company_disbursement_accounts (COALESCE(department_id, -1))
WHERE
    is_default
    AND is_active;

-- ----------------------------------------------------------------------------
-- 3c. BANK_API_CREDENTIALS
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.bank_api_credentials (
        credential_id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
        provider_name VARCHAR(100) NOT NULL,
        base_url VARCHAR(255) NOT NULL,
        client_key VARCHAR(100) NOT NULL,
        client_secret_encrypted TEXT NOT NULL,
        webhook_signing_secret TEXT NOT NULL,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT uq_bank_provider UNIQUE (provider_name)
    );

-- ----------------------------------------------------------------------------
-- 3d. PAYROLL_TRANSFER_BATCHES
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.payroll_transfer_batches (
        transfer_batch_id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
        run_id UUID NOT NULL,
        saga_id UUID,
        external_ref_no VARCHAR(100) NOT NULL,
        bank_batch_id UUID,
        source_account_no VARCHAR(34) NOT NULL,
        file_checksum VARCHAR(128),
        total_records INTEGER NOT NULL DEFAULT 0,
        total_amount NUMERIC(18, 2) NOT NULL DEFAULT 0,
        success_records INTEGER NOT NULL DEFAULT 0,
        failed_records INTEGER NOT NULL DEFAULT 0,
        status VARCHAR(20) NOT NULL DEFAULT 'CREATED',
        failure_reason TEXT,
        sent_at TIMESTAMP,
        last_status_check_at TIMESTAMP,
        completed_at TIMESTAMP,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_ptb_run FOREIGN KEY (run_id) REFERENCES finance.payroll_runs (run_id) ON DELETE CASCADE,
        CONSTRAINT fk_ptb_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances (saga_id) ON DELETE SET NULL,
        CONSTRAINT uq_ptb_ext_ref UNIQUE (external_ref_no),
        CONSTRAINT ck_ptb_status CHECK (
            status IN (
                'CREATED',
                'SENT',
                'PROCESSING',
                'PARTIALLY_COMPLETED',
                'COMPLETED',
                'FAILED'
            )
        )
    );

CREATE INDEX idx_ptb_run ON finance.payroll_transfer_batches (run_id);

CREATE INDEX idx_ptb_saga ON finance.payroll_transfer_batches (saga_id);

CREATE INDEX idx_ptb_bank_batch_id ON finance.payroll_transfer_batches (bank_batch_id);

CREATE INDEX idx_ptb_status ON finance.payroll_transfer_batches (status);

-- ----------------------------------------------------------------------------
-- 3e. PAYROLL_TRANSFER_DETAILS
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.payroll_transfer_details (
        transfer_detail_id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
        transfer_batch_id UUID NOT NULL,
        payroll_id INTEGER NOT NULL,
        employee_id INTEGER NOT NULL,
        dest_bank_code VARCHAR(10) NOT NULL,
        dest_account_no VARCHAR(34) NOT NULL,
        dest_account_name VARCHAR(150),
        amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
        status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
        response_code VARCHAR(20),
        response_message VARCHAR(255),
        bank_transaction_ref VARCHAR(100),
        processed_at TIMESTAMP,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_ptd_batch FOREIGN KEY (transfer_batch_id) REFERENCES finance.payroll_transfer_batches (transfer_batch_id) ON DELETE CASCADE,
        CONSTRAINT fk_ptd_payroll FOREIGN KEY (payroll_id) REFERENCES finance.payroll_history (payroll_id) ON DELETE CASCADE,
        CONSTRAINT fk_ptd_employee FOREIGN KEY (employee_id) REFERENCES hr.employees (employee_id),
        CONSTRAINT ck_ptd_status CHECK (
            status IN ('PENDING', 'SUCCESS', 'FAILED', 'REJECTED')
        ),
        CONSTRAINT uq_ptd_batch_payroll UNIQUE (transfer_batch_id, payroll_id)
    );

CREATE INDEX idx_ptd_batch ON finance.payroll_transfer_details (transfer_batch_id);

CREATE INDEX idx_ptd_payroll ON finance.payroll_transfer_details (payroll_id);

CREATE INDEX idx_ptd_employee ON finance.payroll_transfer_details (employee_id);

CREATE INDEX idx_ptd_status ON finance.payroll_transfer_details (transfer_batch_id, status);

-- ----------------------------------------------------------------------------
-- 3f. INBOUND_WEBHOOK_LOG
-- ----------------------------------------------------------------------------
CREATE TABLE
    finance.inbound_webhook_log (
        webhook_log_id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
        transfer_batch_id UUID,
        external_event_id VARCHAR(150) NOT NULL,
        event_type VARCHAR(100) NOT NULL,
        payload JSONB NOT NULL,
        signature_received VARCHAR(255) NOT NULL,
        is_signature_valid BOOLEAN NOT NULL,
        processing_status VARCHAR(20) NOT NULL DEFAULT 'RECEIVED',
        error_message TEXT,
        received_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        processed_at TIMESTAMP,
        CONSTRAINT fk_iwl_batch FOREIGN KEY (transfer_batch_id) REFERENCES finance.payroll_transfer_batches (transfer_batch_id) ON DELETE SET NULL,
        CONSTRAINT uq_iwl_external_event UNIQUE (external_event_id),
        CONSTRAINT ck_iwl_status CHECK (
            processing_status IN (
                'RECEIVED',
                'PROCESSED',
                'IGNORED_DUPLICATE',
                'INVALID_SIGNATURE',
                'ERROR'
            )
        )
    );

CREATE INDEX idx_iwl_batch ON finance.inbound_webhook_log (transfer_batch_id);

CREATE INDEX idx_iwl_status ON finance.inbound_webhook_log (processing_status);
