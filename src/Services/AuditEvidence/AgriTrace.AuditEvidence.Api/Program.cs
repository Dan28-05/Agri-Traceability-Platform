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
    ServiceName: "AgriTrace.AuditEvidence.Api",
    BoundedContext: "Audit Evidence (Generic/Shared Domain)",
    DatabaseOwner: "audit_db",
    FunctionalRequirements: ["FR-023", "FR-024", "FR-025", "FR-026"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/audit/info");

app.Run();
