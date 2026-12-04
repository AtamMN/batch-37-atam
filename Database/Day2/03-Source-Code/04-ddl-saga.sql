-- create di db payroll_db
-- ============================================================================
-- SECTION 2: SCHEMA SAGA (bagian A — dibuat lebih awal karena fin.payroll_runs
-- butuh FK ke saga.saga_instances)
-- ============================================================================
CREATE SCHEMA IF NOT EXISTS saga;

CREATE TABLE
    saga.task_definitions (
        task_def_id UUID DEFAULT gen_random_uuid () PRIMARY KEY,
        domain_context VARCHAR(50) NOT NULL, -- 'PAYROLL', 'SOFTWARE_DEV', dll.
        task_code VARCHAR(50) NOT NULL,
        task_name VARCHAR(100) NOT NULL,
        sequence_order INTEGER NOT NULL,
        task_type VARCHAR(20) NOT NULL, -- 'AUTO', 'MANUAL', 'NOTIF', 'INTEGRATION'
        assigned_role VARCHAR(50),
        trigger_event VARCHAR(100),
        completion_eventVARCHAR (100),
        timeout_hours INTEGER DEFAULT 24,
        is_required BOOLEAN DEFAULT TRUE,
        can_skip BOOLEAN DEFAULT FALSE,
        retry_count INTEGER DEFAULT 3,
        is_active BOOLEAN DEFAULT TRUE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        CONSTRAINT uq_task_domain_code UNIQUE (domain_context, task_code),
        CONSTRAINT ck_task_def_type CHECK (
            task_type IN ('AUTO', 'MANUAL', 'NOTIF', 'INTEGRATION')
        )
    );

CREATE TABLE
    saga.saga_instances (
        saga_id UUID DEFAULT gen_random_uuid () PRIMARY KEY,
        domain_context VARCHAR(50) NOT NULL, -- 'PAYROLL', 'SOFTWARE_DEV'
        reference_id VARCHAR(100) NOT NULL, -- e.g. 'PAYROLL-2026-07'
        status VARCHAR(20) DEFAULT 'IN_PROGRESS' NOT NULL,
        current_step_code VARCHAR(50),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        CONSTRAINT uq_saga_domain_ref UNIQUE (domain_context, reference_id),
        CONSTRAINT ck_saga_status CHECK (
            status IN ('IN_PROGRESS', 'COMPLETED', 'FAILED', 'CANCELLED')
        )
    );


-- ============================================================================
-- SECTION 4: SCHEMA SAGA (bagian B — tabel yang butuh fin/hr sudah siap)
-- ============================================================================
CREATE TABLE
    saga.saga_tasks (
        task_id UUID DEFAULT gen_random_uuid () PRIMARY KEY,
        saga_id UUID NOT NULL,
        task_name VARCHAR(100) NOT NULL,
        status VARCHAR(20) DEFAULT 'PENDING' NOT NULL,
        -- PENDING, IN_PROGRESS, COMPLETED, FAILED, SKIPPED
        assigned_to_emp_id INTEGER,
        started_at TIMESTAMP,
        completed_at TIMESTAMP,
        due_date TIMESTAMP,
        input_payload JSONB,
        output_payload JSONB,
        error_message TEXT,
        -- TAMBAHAN: ringkasan retry di level task (detail per attempt di saga_task_attempts)
        retry_count INTEGER NOT NULL DEFAULT 0,
        last_attempt_at TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        CONSTRAINT fk_st_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances (saga_id) ON DELETE CASCADE,
        CONSTRAINT fk_st_assignee FOREIGN KEY (assigned_to_emp_id) REFERENCES hr.employees (employee_id) ON DELETE SET NULL,
        -- FIX: cegah task duplikat untuk saga yang sama saat orchestrator retry
        CONSTRAINT uq_saga_task_name UNIQUE (saga_id, task_name),
        CONSTRAINT ck_st_status CHECK (
            status IN (
                'PENDING',
                'IN_PROGRESS',
                'COMPLETED',
                'FAILED',
                'SKIPPED'
            )
        )
    );

CREATE INDEX idx_saga_tasks_saga ON saga.saga_tasks (saga_id);

CREATE INDEX idx_saga_tasks_assignee ON saga.saga_tasks (assigned_to_emp_id);

-- Log tiap percobaan eksekusi task (khusus task tipe INTEGRATION ke bank-service)
CREATE TABLE
    saga.saga_task_attempts (
        attempt_id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
        task_id UUID NOT NULL,
        attempt_no INTEGER NOT NULL,
        status VARCHAR(20) NOT NULL, -- 'SUCCESS' | 'FAILED' | 'TIMEOUT'
        request_payload JSONB,
        response_payload JSONB,
        http_status INTEGER,
        error_message TEXT,
        started_at TIMESTAMP NOT NULL,
        finished_at TIMESTAMP,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_sta_task FOREIGN KEY (task_id) REFERENCES saga.saga_tasks (task_id) ON DELETE CASCADE,
        CONSTRAINT ck_sta_status CHECK (status IN ('SUCCESS', 'FAILED', 'TIMEOUT')),
        CONSTRAINT uq_sta_task_attempt UNIQUE (task_id, attempt_no)
    );

CREATE INDEX idx_sta_task ON saga.saga_task_attempts (task_id);

-- Outbox Events (disiapkan untuk Kafka)
CREATE TABLE
    saga.kafka_outbox_events (
        event_id UUID DEFAULT gen_random_uuid () PRIMARY KEY,
        saga_id UUID NOT NULL,
        task_id UUID,
        aggregate_type VARCHAR(50) DEFAULT 'PAYROLL' NOT NULL,
        event_type VARCHAR(100) NOT NULL,
        payload JSONB NOT NULL,
        status VARCHAR(20) DEFAULT 'PENDING' NOT NULL, -- PENDING, PROCESSED, FAILED
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
        processed_at TIMESTAMP,
        CONSTRAINT fk_outbox_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances (saga_id) ON DELETE CASCADE,
        CONSTRAINT fk_outbox_task FOREIGN KEY (task_id) REFERENCES saga.saga_tasks (task_id) ON DELETE SET NULL,
        -- FIX: cegah event duplikat kalau proses publish gagal lalu di-retry insert
        CONSTRAINT uq_outbox_task_event UNIQUE (task_id, event_type)
    );

CREATE INDEX idx_payroll_outbox_pending ON saga.kafka_outbox_events (status, created_at)
WHERE
    status = 'PENDING';

