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

CREATE TABLE IF NOT EXISTS inbox_events (
    consumer_name   TEXT NOT NULL,
    source          TEXT NOT NULL,
    event_id        UUID NOT NULL,
    processed_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (consumer_name, source, event_id)
);
