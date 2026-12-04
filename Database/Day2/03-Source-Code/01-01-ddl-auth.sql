-- create di db hr_db
-- --- Create Schema Account ---
CREATE SCHEMA IF NOT EXISTS account;

-- --- TABLE: USERS ---
CREATE TABLE account.users (
  user_id             UUID          DEFAULT gen_random_uuid() NOT NULL,
  username            VARCHAR(100)  NOT NULL,
  email               VARCHAR(150)  NOT NULL,
  password_hash       VARCHAR(255)  NOT NULL,   -- Argon2id hash
  full_name           VARCHAR(200),
  phone_number        VARCHAR(20),
  profile_picture_url VARCHAR(500),
  -- Status
  is_active           BOOLEAN       DEFAULT FALSE NOT NULL,  -- false = belum verify email
  is_email_verified   BOOLEAN       DEFAULT FALSE NOT NULL,
  email_verified_at   TIMESTAMP,
  -- Security — lockout mechanism
  failed_attempts     INTEGER       DEFAULT 0 NOT NULL,  -- jumlah login gagal
  locked_until        TIMESTAMP,                                 -- null = tidak terkunci
  last_login_at       TIMESTAMP,
  last_login_ip       VARCHAR(45),                               -- IPv4 atau IPv6
  -- Password reset
  password_reset_token   VARCHAR(255),
  password_reset_expires TIMESTAMP,
  -- Timestamps
  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  deleted_at          TIMESTAMP,                                 -- soft delete

  CONSTRAINT pk_users           PRIMARY KEY (user_id),
  CONSTRAINT uq_users_username  UNIQUE (username),
  CONSTRAINT uq_users_email     UNIQUE (email),
  CONSTRAINT ck_users_attempts  CHECK (failed_attempts >= 0)
);

-- --- TABLE: ROLES ---
CREATE TABLE account.roles (
  role_id     UUID          DEFAULT gen_random_uuid() NOT NULL,
  role_code   VARCHAR(50)   NOT NULL,   -- contoh: 'ADMIN', 'MANAGER', 'USER'
  role_name   VARCHAR(100)  NOT NULL,   -- contoh: 'Administrator'
  description VARCHAR(255),
  is_active   BOOLEAN       DEFAULT TRUE NOT NULL,
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_roles         PRIMARY KEY (role_id),
  CONSTRAINT uq_roles_code    UNIQUE (role_code)
);

-- --- TABLE: USER_ROLES ---
CREATE TABLE account.user_roles (
  user_id     UUID      NOT NULL,
  role_id     UUID      NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  assigned_by UUID,   -- user_id yang assign role ini
  expires_at  TIMESTAMP,    -- NULL = tidak expired

  CONSTRAINT pk_user_roles  PRIMARY KEY (user_id, role_id),
  CONSTRAINT fk_ur_user     FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_ur_role     FOREIGN KEY (role_id) REFERENCES account.roles(role_id) ON DELETE CASCADE
);


-- --- TABLE: PERMISSIONS ---
CREATE TABLE account.permissions (
  permission_id   UUID          DEFAULT gen_random_uuid() NOT NULL,
  permission_code VARCHAR(100)  NOT NULL,   -- contoh: 'dept:read', 'dept:write'
  module          VARCHAR(50)   NOT NULL,   -- contoh: 'DEPARTMENT', 'EMPLOYEE'
  action  VARCHAR(50)   NOT NULL,   -- contoh: 'READ', 'WRITE', 'DELETE'
  description VARCHAR(255),
  created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_permissions       PRIMARY KEY (permission_id),
  CONSTRAINT uq_permissions_code  UNIQUE (permission_code)
);

-- --- TABLE: ROLE_PERMISSIONS ---
CREATE TABLE account.role_permissions (
  role_id       UUID      NOT NULL,
  permission_id UUID      NOT NULL,
  granted_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  granted_by    UUID,   -- user_id yang assign permission account.ini (bisa nullable)

  CONSTRAINT pk_role_permissions
    PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rp_role
    FOREIGN KEY (role_id)   REFERENCES account.roles(role_id) ON DELETE CASCADE,
  CONSTRAINT fk_rp_permission
    FOREIGN KEY (permission_id) REFERENCES account.permissions(permission_id) ON DELETE CASCADE
);


-- --- TABLE: USER_TOKENS ---
CREATE TABLE account.user_tokens (
  token_id    UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id     UUID          NOT NULL,
  token_type  VARCHAR(20)   NOT NULL,   -- 'REFRESH' | 'ACCESS_JTI'
  token_value VARCHAR(500)  NOT NULL,   -- refresh token value atau JTI dari JWT
  device_info VARCHAR(255),             -- user-agent / device name
  ip_address  VARCHAR(45),
  expires_at  TIMESTAMP     NOT NULL,
  is_revoked  BOOLEAN       DEFAULT FALSE NOT NULL,
  revoked_at  TIMESTAMP,
  revoked_by  VARCHAR(50),              -- 'LOGOUT' | 'ADMIN' | 'EXPIRED'
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_user_tokens         PRIMARY KEY (token_id),
  CONSTRAINT fk_ut_user             FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT ck_ut_type             CHECK (token_type IN ('REFRESH', 'ACCESS_JTI'))
);


-- --- TABLE: OTP_CODES ---
CREATE TABLE account.otp_codes (
  otp_id       UUID         DEFAULT gen_random_uuid() NOT NULL,
  user_id      UUID         NOT NULL,
  otp_hash     VARCHAR(255) NOT NULL,   -- Argon2id hash dari OTP plain text
  purpose      VARCHAR(30)  NOT NULL,    -- tipe OTP
  expires_at   TIMESTAMP    NOT NULL,
  attempts     INTEGER      DEFAULT 0 NOT NULL,   -- jumlah percobaan salah
  max_attempts INTEGER      DEFAULT 3 NOT NULL,   -- batas max percobaan
  is_used      BOOLEAN      DEFAULT FALSE NOT NULL,   -- true = sudah dipakai
  used_at      TIMESTAMP,
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_otp_codes     PRIMARY KEY (otp_id),
  CONSTRAINT fk_otp_user      FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT ck_otp_purpose   CHECK (purpose IN (
                                'EMAIL_VERIFY',    -- verifikasi email signup
                                'PASSWORD_RESET',  -- reset password
                                'TWO_FACTOR',      -- 2FA login
                                'PIN_SETUP',       -- setup PIN pertama kali
                                'PIN_RESET'        -- reset PIN
                              )),
  CONSTRAINT ck_otp_attempts  CHECK (attempts >= 0)
);




-- --- TABLE: AUDIT_LOGS ---
CREATE TABLE account.audit_logs (
  log_id      UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id     UUID,                   -- NULL jika belum login (contoh: failed login)
  action VARCHAR(50)   NOT NULL,   -- tipe aksi
  status      VARCHAR(10)   NOT NULL,   -- 'SUCCESS' | 'FAILED'
  ip_address  VARCHAR(45),
  user_agent  VARCHAR(500),
  detail      VARCHAR(1000),           -- info tambahan (contoh: "wrong password attempt 3/5")
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_audit_logs    PRIMARY KEY (log_id),
  CONSTRAINT fk_al_user       FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE SET NULL,
  CONSTRAINT ck_al_action CHECK (action IN (
                                'LOGIN',
                                'LOGOUT',
                                'REGISTER',
                                'EMAIL_VERIFY',
                                'PASSWORD_RESET',
                                'PASSWORD_CHANGE',
                                'PIN_SETUP',
                                'PIN_VERIFY',
                                'TOKEN_REFRESH',
                                'TOKEN_REVOKE',
                                'ROLE_ASSIGN',
                                'ROLE_REMOVE',
                                'ACCOUNT_LOCK',
                                'ACCOUNT_UNLOCK'
                              )),
  CONSTRAINT ck_al_status     CHECK (status IN ('SUCCESS', 'FAILED', 'BLOCKED'))
);




-- 2. CREATE INDEXES


-- users
CREATE INDEX idx_users_email      ON account.users(email);
CREATE INDEX idx_users_username   ON account.users(username);
CREATE INDEX idx_users_active     ON account.users(is_active, deleted_at);

-- user_tokens
CREATE INDEX idx_ut_user_type     ON account.user_tokens(user_id, token_type, is_revoked);
CREATE INDEX idx_ut_token_value   ON account.user_tokens(token_value);
CREATE INDEX idx_ut_expires       ON account.user_tokens(expires_at, is_revoked);

-- otp_codes
CREATE INDEX idx_otp_user_purpose ON account.otp_codes(user_id, purpose, is_used);
CREATE INDEX idx_otp_expires      ON account.otp_codes(expires_at, is_used);

-- audit_logs
CREATE INDEX idx_al_user_action   ON account.audit_logs(user_id, action);
CREATE INDEX idx_al_created       ON account.audit_logs(created_at);

-- user_roles
CREATE INDEX idx_ur_user          ON account.user_roles(user_id);
CREATE INDEX idx_ur_role          ON account.user_roles(role_id);

-- role_permissions
CREATE INDEX idx_rp_role          ON account.role_permissions(role_id);



-- 3. SEED DATA (Menggunakan UUID bawaan postgres otomatis)


-- Roles
INSERT INTO account.roles (role_code, role_name, description) VALUES
  ('SUPER_ADMIN', 'Super Administrator', 'Akses penuh ke semua fitur dan konfigurasi sistem'),
  ('ADMIN', 'Administrator', 'Kelola user, role, dan konfigurasi aplikasi'),
  ('MANAGER', 'Manager', 'Approve dan review data — akses read/write sebagian besar modul'),
  ('USER', 'Regular User', 'Akses standar — read dan submit data'),
  ('VIEWER', 'Viewer', 'Read-only — tidak bisa create/edit/delete');

-- Permissions
INSERT INTO account.permissions (permission_code, module, action, description) VALUES
  ('user:read',        'USER',       'READ',   'Lihat daftar dan detail user'),
  ('user:write',       'USER',       'WRITE','Lihat daftar dan detail menus');