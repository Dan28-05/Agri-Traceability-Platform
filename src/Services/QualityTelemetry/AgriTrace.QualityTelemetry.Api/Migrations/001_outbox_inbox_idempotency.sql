-- Standard technical tables required by SRS INT-01, INT-02, BR-020
CREATE TABLE IF NOT EXISTS outbox_events (
    event_id        UUID PRIMARY KEY,
    source          TEXT NOT NULL,
    event_type      TEXT NOT NULL,
    subject         TEXT NOT NULL,
    correlation_id  UUID NOT NULL,
    payload_json    JSONB NOT NULL,
    occurred_at     TIMESTAMPTZ NOT NULL,
    recorded_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    published_at    TIMESTAMPTZ NULL
);

CREATE INDEX IF NOT EXISTS idx_outbox_unpublished ON outbox_events (recorded_at) WHERE published_at IS NULL;

CREATE TABLE IF NOT EXISTS inbox_events (
    consumer_name   TEXT NOT NULL,
    source          TEXT NOT NULL,
    event_id        UUID NOT NULL,
    processed_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (consumer_name, source, event_id)
);

CREATE TABLE IF NOT EXISTS idempotency_records (
    operation_id    UUID PRIMARY KEY,
    request_digest  TEXT NOT NULL,
    status_code     INT NOT NULL,
    response_json   JSONB NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at      TIMESTAMPTZ NOT NULL
);
