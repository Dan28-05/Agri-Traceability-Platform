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
    ServiceName: "AgriTrace.FarmCompliance.Api",
    BoundedContext: "Farm Compliance (Support Domain)",
    DatabaseOwner: "farm_db",
    FunctionalRequirements: ["FR-002", "FR-003", "FR-027", "FR-030", "FR-031", "FR-032"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/farm/info");

app.Run();
