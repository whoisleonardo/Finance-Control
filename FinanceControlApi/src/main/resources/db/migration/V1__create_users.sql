CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    user_name VARCHAR(255),
    monthly_income NUMERIC(19,2) NOT NULL DEFAULT 0,
    needs_pct NUMERIC(5,4) NOT NULL DEFAULT 0.5000,
    wants_pct NUMERIC(5,4) NOT NULL DEFAULT 0.3000,
    save_pct NUMERIC(5,4) NOT NULL DEFAULT 0.2000,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
