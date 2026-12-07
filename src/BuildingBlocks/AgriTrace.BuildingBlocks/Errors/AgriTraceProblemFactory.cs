using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace AgriTrace.BuildingBlocks.Errors;

public sealed record InvalidParamDetail(string Pointer, string Code);

/// <summary>
/// Chuan loi RFC 9457 (application/problem+json) kem code va correlationId (SRS Muc 7.1).
/// </summary>
public static class AgriTraceProblemFactory
{
    public const string CorrelationHeader = "X-Correlation-Id";
    public const string IdempotencyKeyHeader = "Idempotency-Key";

    public static IResult Create(
        HttpContext httpContext,
        int statusCode,
        string code,
        string title,
        string detail,
        IReadOnlyList<InvalidParamDetail>? invalidParams = null)
    {
        var correlationId = GetOrCreateCorrelationId(httpContext);
        var extensions = new Dictionary<string, object?>
        {
            ["code"] = code,
            ["correlationId"] = correlationId
        };

        if (invalidParams is { Count: > 0 })
        {
            extensions["invalidParams"] = invalidParams;
        }

        return Results.Problem(
            type: $"https://trace.agritrace.local/problems/{code.ToLowerInvariant().Replace('_', '-')}",
            title: title,
            statusCode: statusCode,
            detail: detail,
            extensions: extensions);
    }

    public static string GetOrCreateCorrelationId(HttpContext httpContext)
    {
        if (httpContext.Items.TryGetValue(CorrelationHeader, out var existing) && existing is string id)
        {
            return id;
        }

        var incoming = httpContext.Request.Headers[CorrelationHeader].FirstOrDefault();
        var resolved = string.IsNullOrWhiteSpace(incoming) ? Guid.NewGuid().ToString() : incoming;
        httpContext.Items[CorrelationHeader] = resolved;
        return resolved;
    }
}
