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
    ServiceName: "AgriTrace.TracePortal.Api",
    BoundedContext: "Trace Portal (Support Domain)",
    DatabaseOwner: "trace_db",
    FunctionalRequirements: ["FR-016", "FR-017", "FR-018", "FR-021", "FR-028", "FR-037", "FR-038"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/trace/info");

app.Run();
