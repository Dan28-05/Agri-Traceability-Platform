using AgriTrace.BuildingBlocks.Web;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddReverseProxy()
    .LoadFromConfig(builder.Configuration.GetSection("ReverseProxy"));

var app = builder.Build();

app.UseAgriTraceCorrelation();
app.UseExceptionHandler();

app.MapGet("/health/live", () => Results.Ok(new
{
    status = "LIVE",
    service = "AgriTrace.Gateway",
    timestampUtc = DateTimeOffset.UtcNow
}));

app.MapReverseProxy();

app.Run();
