using System.Text.Json.Serialization;

namespace AgriTrace.BuildingBlocks.Messaging;

/// <summary>
/// CloudEvents 1.0 envelope theo SRS Muc 7.4.
/// </summary>
public sealed record CloudEventEnvelope<TData>
{
    [JsonPropertyName("specversion")]
    public string SpecVersion { get; init; } = "1.0";

    [JsonPropertyName("id")]
    public Guid Id { get; init; } = Guid.NewGuid();

    [JsonPropertyName("source")]
    public required string Source { get; init; }

    [JsonPropertyName("type")]
    public required string Type { get; init; }

    [JsonPropertyName("subject")]
    public required string Subject { get; init; }

    [JsonPropertyName("time")]
    public DateTimeOffset Time { get; init; } = DateTimeOffset.UtcNow;

    [JsonPropertyName("datacontenttype")]
    public string DataContentType { get; init; } = "application/json";

    [JsonPropertyName("dataschema")]
    public required string DataSchema { get; init; }

    [JsonPropertyName("correlationid")]
    public required Guid CorrelationId { get; init; }

    [JsonPropertyName("causationid")]
    public Guid? CausationId { get; init; }

    [JsonPropertyName("traceparent")]
    public string? TraceParent { get; init; }

    [JsonPropertyName("data")]
    public required TData Data { get; init; }
}

/// <summary>
/// Ban ghi transactional outbox (INT-01).
/// </summary>
public sealed record OutboxEventRecord(
    Guid EventId,
    string Source,
    string EventType,
    string Subject,
    Guid CorrelationId,
    string PayloadJson,
    DateTimeOffset OccurredAt,
    DateTimeOffset RecordedAt,
    DateTimeOffset? PublishedAt);

/// <summary>
/// Ban ghi transactional inbox chong trung lap (INT-02).
/// </summary>
public sealed record InboxEventRecord(
    string ConsumerName,
    string Source,
    Guid EventId,
    DateTimeOffset ProcessedAt);
