using AgriTrace.BuildingBlocks.Web;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddOpenApi();

var app = builder.Build();

app.UseAgriTraceCorrelation();
app.UseExceptionHandler();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

var metadata = new ServiceMetadata(
    ServiceName: "AgriTrace.QualityTelemetry.Api",
    BoundedContext: "Quality and Telemetry (Support Domain)",
    DatabaseOwner: "quality_db",
    FunctionalRequirements: ["FR-007", "FR-012", "FR-013", "FR-014", "FR-015", "FR-034", "FR-035", "FR-036"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/quality/info");

app.Run();
