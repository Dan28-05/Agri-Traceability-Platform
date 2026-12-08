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
    ServiceName: "AgriTrace.LotLineage.Api",
    BoundedContext: "Lot and Lineage (Core Domain)",
    DatabaseOwner: "lot_db",
    FunctionalRequirements: ["FR-004", "FR-005", "FR-006", "FR-007", "FR-009", "FR-010", "FR-011", "FR-015", "FR-020", "FR-033"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/lot/info");

app.Run();
