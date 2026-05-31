CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    amount NUMERIC(19,2) NOT NULL,
    kind VARCHAR(20) NOT NULL,
    bucket VARCHAR(20) NOT NULL,
    category_id UUID REFERENCES categories(id),
    account_id UUID REFERENCES accounts(id),
    date TIMESTAMPTZ NOT NULL,
    note TEXT,
    installment_plan_id UUID,
    installment_index INTEGER,
    is_paid BOOLEAN NOT NULL DEFAULT true,
    is_recurring BOOLEAN NOT NULL DEFAULT false,
    synced_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX idx_transactions_user_date ON transactions(user_id, date);
CREATE INDEX idx_transactions_user_bucket ON transactions(user_id, bucket);
CREATE INDEX idx_transactions_installment_plan ON transactions(installment_plan_id);
