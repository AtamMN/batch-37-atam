-- create di db hr_db
-- ============================================================
-- Support : Google, GitHub, Linkedin
-- Flow    : Authorization Code + PKCE
-- ============================================================


-- 1. OAUTH2 PROVIDERS — Master data provider yang didukung
CREATE TABLE account.oauth_providers (
  provider_id       UUID          DEFAULT gen_random_uuid() NOT NULL,
  provider_code     VARCHAR(30)   NOT NULL,   -- 'google' | 'github' | 'facebook' | 'microsoft' | 'apple' | 'linkedin'
  provider_name     VARCHAR(100)  NOT NULL,   -- 'Google', 'GitHub', dll
  client_id         VARCHAR(500)  NOT NULL,   -- OAuth client ID dari provider
  client_secret     VARCHAR(500)  NOT NULL,   -- OAuth client secret (encrypted di app layer)
  authorization_url VARCHAR(500)  NOT NULL,   -- endpoint untuk redirect user
  token_url         VARCHAR(500)  NOT NULL,   -- endpoint untuk tukar code → token
  userinfo_url      VARCHAR(500),             -- endpoint untuk ambil profile user
  scope             VARCHAR(500)  NOT NULL,   -- e.g. 'openid email profile'
  redirect_uri      VARCHAR(500)  NOT NULL,   -- callback URL di aplikasi kita
  is_active         BOOLEAN       DEFAULT TRUE NOT NULL,
  created_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_providers      PRIMARY KEY (provider_id),
  CONSTRAINT uq_oauth_provider_code  UNIQUE (provider_code),
  CONSTRAINT ck_oauth_provider_code  CHECK (provider_code IN (
    'google', 'github', 'facebook', 'microsoft', 'apple', 'linkedin'
  ))
);

COMMENT ON TABLE  account.oauth_providers             IS 'Master konfigurasi OAuth2 provider — satu baris per provider';
COMMENT ON COLUMN account.oauth_providers.client_secret IS 'Simpan terenkripsi — jangan plain text di DB production';

-- Seed default providers
INSERT INTO account.oauth_providers
  (provider_code, provider_name, client_id, client_secret, authorization_url, token_url, userinfo_url, scope, redirect_uri)
VALUES
(
  'google', 'Google',
  'your-google-client-id',
  'your-google-client-secret',
  'https://accounts.google.com/o/oauth2/v2/auth',
  'https://oauth2.googleapis.com/token',
  'https://www.googleapis.com/oauth2/v3/userinfo',
  'openid email profile',
  'http://localhost:3000/api/auth/oauth/google/callback'
),
(
  'github', 'GitHub',
  'your-github-client-id',
  'your-github-client-secret',
  'https://github.com/login/oauth/authorize',
  'https://github.com/login/oauth/access_token',
  'https://api.github.com/user',
  'read:user user:email',
  'http://localhost:3000/api/auth/oauth/github/callback'
);



-- 2. USER OAUTH ACCOUNTS — Link antara user kita dan akun OAuth provider
CREATE TABLE account.user_oauth_accounts (
  oauth_account_id    UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id             UUID          NOT NULL,   -- FK ke account.users
  provider_id         UUID          NOT NULL,   -- FK ke oauth_providers
  provider_code       VARCHAR(30)   NOT NULL,   -- denormalize untuk query cepat

  -- ID user di sisi provider
  provider_user_id    VARCHAR(255)  NOT NULL,   -- e.g. '1234567890' (Google sub)
  provider_username   VARCHAR(200),             -- username di provider (GitHub username)
  provider_email      VARCHAR(150),             -- email dari provider
  provider_name       VARCHAR(200),             -- display name dari provider
  provider_avatar_url VARCHAR(500),             -- foto profil dari provider

  -- Token dari provider (untuk keperluan API calls ke provider)
  access_token        TEXT,                     -- encrypted — token akses ke provider API
  refresh_token       TEXT,                     -- encrypted — untuk refresh access token
  token_expires_at    TIMESTAMP,                -- kapan access token expired
  id_token            TEXT,                     -- JWT id_token dari OpenID Connect

  -- Raw profile dari provider (untuk referensi/debugging)
  raw_profile         JSONB,                    -- full profile JSON dari provider

  -- Status
  is_active           BOOLEAN       DEFAULT TRUE NOT NULL,
  last_used_at        TIMESTAMP,               -- terakhir login via provider ini

  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_user_oauth_accounts      PRIMARY KEY (oauth_account_id),
  CONSTRAINT uq_oauth_provider_user      UNIQUE (provider_id, provider_user_id), -- satu akun provider hanya link ke satu user
  CONSTRAINT uq_oauth_user_provider      UNIQUE (user_id, provider_id),           -- satu user hanya satu akun per provider
  CONSTRAINT fk_uoa_user                 FOREIGN KEY (user_id)
    REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_uoa_provider             FOREIGN KEY (provider_id)
    REFERENCES account.oauth_providers(provider_id) ON DELETE RESTRICT
);

COMMENT ON TABLE  account.user_oauth_accounts            IS 'Link user internal dengan akun OAuth provider — satu user bisa punya banyak provider';
COMMENT ON COLUMN account.user_oauth_accounts.access_token  IS 'Enkripsi sebelum simpan — AES-256 atau vault';
COMMENT ON COLUMN account.user_oauth_accounts.refresh_token IS 'Enkripsi sebelum simpan — dipakai untuk refresh token provider tanpa login ulang';
COMMENT ON COLUMN account.user_oauth_accounts.raw_profile   IS 'Full JSON dari provider userinfo endpoint — untuk audit/debugging';

CREATE INDEX idx_uoa_user_id       ON account.user_oauth_accounts(user_id);
CREATE INDEX idx_uoa_provider_user ON account.user_oauth_accounts(provider_id, provider_user_id);
CREATE INDEX idx_uoa_provider_code ON account.user_oauth_accounts(provider_code);



-- 3. OAUTH2 AUTHORIZATION STATES — PKCE + State untuk keamanan
-- Simpan state sementara saat Authorization Code Flow berlangsung
-- Dibersihkan setelah callback berhasil atau expired
CREATE TABLE account.oauth_states (
  state_id          UUID          DEFAULT gen_random_uuid() NOT NULL,
  state_value       VARCHAR(255)  NOT NULL,   -- random string, dikirim ke provider + dicek saat callback
  code_verifier     VARCHAR(500),             -- PKCE code verifier (plain text, hashed saat kirim ke provider)
  code_challenge    VARCHAR(500),             -- PKCE code challenge (S256 hash dari code_verifier)
  provider_code     VARCHAR(30)   NOT NULL,
  redirect_after    VARCHAR(500),             -- URL tujuan setelah OAuth selesai (deep link / dashboard)
  device_info       VARCHAR(500),             -- user agent saat memulai OAuth
  ip_address        VARCHAR(45),
  expires_at        TIMESTAMP     NOT NULL,   -- biasanya 10 menit
  is_used           BOOLEAN       DEFAULT FALSE NOT NULL,
  used_at           TIMESTAMP,

  created_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_states      PRIMARY KEY (state_id),
  CONSTRAINT uq_oauth_state_value UNIQUE (state_value)
);

COMMENT ON TABLE  account.oauth_states             IS 'Temporary state untuk PKCE + CSRF protection saat OAuth flow berlangsung';
COMMENT ON COLUMN account.oauth_states.state_value IS 'Random UUID/string — dikirim ke provider sebagai ?state= param, dicek saat callback';
COMMENT ON COLUMN account.oauth_states.code_verifier IS 'PKCE: random 43-128 char string, disimpan server side';
COMMENT ON COLUMN account.oauth_states.code_challenge IS 'PKCE: BASE64URL(SHA256(code_verifier)) — dikirim ke provider';

CREATE INDEX idx_oauth_states_value   ON account.oauth_states(state_value, is_used);
CREATE INDEX idx_oauth_states_expires ON account.oauth_states(expires_at) WHERE is_used = FALSE;



-- 4. OAUTH2 CLIENT APPLICATIONS — Kalau system kita mo jadi OAuth2 Server
-- Third-party app yang mau OAuth ke sistem kita
CREATE TABLE account.oauth_clients (
  client_id           UUID          DEFAULT gen_random_uuid() NOT NULL,
  client_name         VARCHAR(200)  NOT NULL,   -- nama aplikasi
  client_key          VARCHAR(255)  NOT NULL,   -- public client ID (dikirim di request)
  client_secret_hash  VARCHAR(255),             -- Argon2 hash dari client secret (null untuk public client)
  client_type         VARCHAR(20)   DEFAULT 'CONFIDENTIAL' NOT NULL,
  -- 'CONFIDENTIAL' : punya client_secret (server-side app)
  -- 'PUBLIC'       : tidak punya secret (SPA, mobile app) — wajib PKCE

  -- Allowed redirect URIs (JSON array)
  allowed_redirect_uris JSONB       NOT NULL,
  -- e.g. ["https://google.co.id/callback", "  'http://localhost:3000/api/auth/oauth/github/callback'"]

  -- Allowed scopes
  allowed_scopes      VARCHAR(500),
  -- e.g. "openid email profile read:bookings"

  -- Grant types yang diizinkan
  allowed_grants      JSONB         DEFAULT '["authorization_code"]' NOT NULL,
  -- e.g. ["authorization_code", "refresh_token", "client_credentials"]

  -- Token lifetimes (detik)
  access_token_ttl    INTEGER       DEFAULT 900,     -- 15 menit
  refresh_token_ttl   INTEGER       DEFAULT 604800,  -- 7 hari

  -- Info apps
  app_description     TEXT,
  app_logo_url        VARCHAR(500),
  app_website_url     VARCHAR(500),
  contact_email       VARCHAR(150),

  -- Status
  is_active           BOOLEAN       DEFAULT TRUE  NOT NULL,
  is_trusted          BOOLEAN       DEFAULT FALSE NOT NULL, -- skip consent screen
  created_by          UUID          NOT NULL,
  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_clients        PRIMARY KEY (client_id),
  CONSTRAINT uq_oauth_client_key     UNIQUE (client_key),
  CONSTRAINT fk_oc_created_by        FOREIGN KEY (created_by)
    REFERENCES account.users(user_id),
  CONSTRAINT ck_oc_type              CHECK (client_type IN ('CONFIDENTIAL', 'PUBLIC'))
);

COMMENT ON TABLE  account.oauth_clients                IS 'Third-party apps yang OAuth ke sistem kita — kita sebagai Authorization Server';
COMMENT ON COLUMN account.oauth_clients.is_trusted     IS 'TRUE = skip consent screen (first-party apps)';
COMMENT ON COLUMN account.oauth_clients.client_type    IS 'CONFIDENTIAL=ada secret (server app), PUBLIC=no secret (SPA/mobile) wajib PKCE';



-- 6. TAMBAH KOLOM DI account.users — support OAuth user


-- User yang daftar via OAuth tidak punya password
-- Tambah flag untuk membedakan user password-based vs OAuth-only
ALTER TABLE account.users
  ADD COLUMN IF NOT EXISTS auth_provider    VARCHAR(30) DEFAULT 'local',
  -- 'local' | 'google' | 'github' | 'facebook' | 'microsoft' | 'apple'
  -- 'local' = daftar via email+password biasa
  -- selain 'local' = first provider yang dipakai saat pertama register

  ADD COLUMN IF NOT EXISTS has_password     BOOLEAN DEFAULT TRUE NOT NULL;
  -- FALSE kalau user daftar via OAuth dan belum set password

COMMENT ON COLUMN account.users.auth_provider IS 'Provider pertama yang dipakai saat register — local artinya email+password';
COMMENT ON COLUMN account.users.has_password  IS 'FALSE = user OAuth-only, belum punya password — perlu set password dulu kalau mau login local';

-- Update existing users (semua yang sudah ada dianggap local)
UPDATE account.users
SET auth_provider = 'local', has_password = TRUE
WHERE auth_provider IS NULL;



-- 7. UPDATE AUDIT_LOGS — tambah action OAuth
-- Drop dan recreate constraint untuk tambah OAuth actions
ALTER TABLE account.audit_logs
  DROP CONSTRAINT ck_al_action;

ALTER TABLE account.audit_logs
  ADD CONSTRAINT ck_al_action CHECK (action IN (
    -- Existing actions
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
    'ACCOUNT_UNLOCK',
    -- OAuth2 actions baru
    'OAUTH_LOGIN',           -- login via OAuth provider berhasil
    'OAUTH_REGISTER',        -- register baru via OAuth
    'OAUTH_LINK',            -- link akun OAuth ke user yang sudah ada
    'OAUTH_UNLINK',          -- unlink provider dari user
    'OAUTH_TOKEN_EXCHANGE',  -- tukar auth code dengan token
    'OAUTH_CALLBACK_FAILED'  -- callback dari provider gagal
  ));



-- 8. INDEXES TAMBAHAN
CREATE INDEX idx_users_auth_provider ON account.users(auth_provider);
CREATE INDEX idx_users_has_password  ON account.users(has_password);

-- Dibutuhkan untuk flow "link akun" (user sudah login, lalu hubungkan provider)
ALTER TABLE account.oauth_states
  ADD COLUMN IF NOT EXISTS user_id UUID,
  ADD CONSTRAINT fk_oauth_states_user FOREIGN KEY (user_id)
    REFERENCES account.users(user_id) ON DELETE CASCADE;

COMMENT ON COLUMN account.oauth_states.user_id IS 'NULL = login/register via OAuth; terisi = link provider ke user yang sedang login';