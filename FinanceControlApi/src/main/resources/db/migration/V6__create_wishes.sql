CREATE TABLE wishes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    value NUMERIC(19,2) NOT NULL,
    saved NUMERIC(19,2) NOT NULL DEFAULT 0,
    category_id UUID REFERENCES categories(id),
    pace_raw VARCHAR(20) NOT NULL DEFAULT 'balanced',
    synced_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX idx_wishes_user_id ON wishes(user_id);
