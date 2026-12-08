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
    ServiceName: "AgriTrace.Logistics.Api",
    BoundedContext: "Logistics (Support Domain)",
    DatabaseOwner: "logistics_db",
    FunctionalRequirements: ["FR-008", "FR-009", "FR-010", "FR-030"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/logistics/info");

app.Run();
