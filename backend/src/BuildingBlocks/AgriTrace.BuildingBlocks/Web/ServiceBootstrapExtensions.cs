using AgriTrace.BuildingBlocks.Errors;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;

namespace AgriTrace.BuildingBlocks.Web;

public sealed record ServiceMetadata(
    string ServiceName,
    string BoundedContext,
    string DatabaseOwner,
    string[] FunctionalRequirements);

public static class ServiceBootstrapExtensions
{
    public static IApplicationBuilder UseAgriTraceCorrelation(this IApplicationBuilder app)
    {
        return app.Use(async (context, next) =>
        {
            var correlationId = AgriTraceProblemFactory.GetOrCreateCorrelationId(context);
            context.Response.OnStarting(() =>
            {
                context.Response.Headers[AgriTraceProblemFactory.CorrelationHeader] = correlationId;
                return Task.CompletedTask;
            });
            await next();
        });
    }

    public static IEndpointRouteBuilder MapAgriTraceStandardEndpoints(
        this IEndpointRouteBuilder endpoints,
        ServiceMetadata metadata,
        string infoRoute)
    {
        endpoints.MapGet("/health/live", () => Results.Ok(new
        {
            status = "LIVE",
            service = metadata.ServiceName,
            timestampUtc = DateTimeOffset.UtcNow
        }));

        endpoints.MapGet("/health/ready", () => Results.Ok(new
        {
            status = "READY",
            service = metadata.ServiceName,
            database = metadata.DatabaseOwner,
            timestampUtc = DateTimeOffset.UtcNow
        }));

        endpoints.MapGet(infoRoute, (HttpContext ctx) => Results.Ok(new
        {
            metadata.ServiceName,
            metadata.BoundedContext,
            metadata.DatabaseOwner,
            metadata.FunctionalRequirements,
            correlationId = AgriTraceProblemFactory.GetOrCreateCorrelationId(ctx)
        }));

        return endpoints;
    }
}
