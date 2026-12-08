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
    ServiceName: "AgriTrace.Recall.Api",
    BoundedContext: "Recall (Core Domain)",
    DatabaseOwner: "recall_db",
    FunctionalRequirements: ["FR-019", "FR-020", "FR-021", "FR-022"]);

app.MapAgriTraceStandardEndpoints(metadata, "/api/v1/recall/info");

app.Run();
