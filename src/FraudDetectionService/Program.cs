var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => "FraudDetectionService v1.0");
app.MapGet("/health", () => "Healthy");
app.MapGet("/test", () => new 
{ 
    service = "Fraud Detection",
    status = "Running",
    aiEnabled = false,
    version = "1.0"
});

app.Run();
