#!/bin/bash

echo "Fixing build errors for AjuaBank..."
echo "===================================="

# 1. Create missing Program.cs files
echo "1. Creating missing Program.cs files..."

# FraudDetectionService
cat > src/FraudDetectionService/Program.cs << 'EOF'
using AjuaBank.FraudDetectionService.EventHandlers;
using AjuaBank.FraudDetectionService.Services;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddSingleton<IAIFraudDetector, AIFraudDetector>();
builder.Services.AddSingleton<IMessagePublisher, RabbitMQPublisher>();
builder.Services.AddHostedService<TransactionEventHandler>();
builder.Services.AddHealthChecks();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();
app.MapHealthChecks("/health");

app.Run();
EOF

# AuthService
cat > src/AuthService/Program.cs << 'EOF'
using AjuaBank.AuthService.Data;
using AjuaBank.AuthService.Services;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddDbContext<AuthDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddAuthentication().AddJwtBearer();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();

using (var scope = app.Services.CreateScope())
{
    var dbContext = scope.ServiceProvider.GetRequiredService<AuthDbContext>();
    dbContext.Database.EnsureCreated();
}

app.Run();
EOF

# TransactionService
cat > src/TransactionService/Program.cs << 'EOF'
using AjuaBank.TransactionService.Data;
using AjuaBank.TransactionService.Services;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddDbContext<TransactionDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));
builder.Services.AddSingleton<IMessagePublisher, RabbitMQPublisher>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();

using (var scope = app.Services.CreateScope())
{
    var dbContext = scope.ServiceProvider.GetRequiredService<TransactionDbContext>();
    dbContext.Database.EnsureCreated();
}

app.Run();
EOF

# 2. Create missing IMessagePublisher files
echo "2. Creating IMessagePublisher implementations..."

# FraudDetectionService
mkdir -p src/FraudDetectionService/Services

cat > src/FraudDetectionService/Services/IMessagePublisher.cs << 'EOF'
namespace AjuaBank.FraudDetectionService.Services;

public interface IMessagePublisher
{
    Task PublishAsync<T>(string routingKey, T message);
}
EOF

cat > src/FraudDetectionService/Services/RabbitMQPublisher.cs << 'EOF'
using RabbitMQ.Client;
using System.Text;
using System.Text.Json;

namespace AjuaBank.FraudDetectionService.Services;

public class RabbitMQPublisher : IMessagePublisher, IDisposable
{
    private readonly IConnection _connection;
    private readonly IModel _channel;
    private readonly ILogger<RabbitMQPublisher> _logger;
    
    public RabbitMQPublisher(IConfiguration configuration, ILogger<RabbitMQPublisher> logger)
    {
        _logger = logger;
        var factory = new ConnectionFactory
        {
            HostName = configuration["RabbitMQ:Host"] ?? "localhost",
            UserName = configuration["RabbitMQ:Username"] ?? "admin",
            Password = configuration["RabbitMQ:Password"] ?? "admin123",
            Port = 5672
        };
        _connection = factory.CreateConnection();
        _channel = _connection.CreateModel();
        _channel.ExchangeDeclare(exchange: "fraud", type: ExchangeType.Direct, durable: true);
        _logger.LogInformation("RabbitMQ publisher initialized");
    }
    
    public Task PublishAsync<T>(string routingKey, T message)
    {
        var json = JsonSerializer.Serialize(message);
        var body = Encoding.UTF8.GetBytes(json);
        _channel.BasicPublish(exchange: "fraud", routingKey: routingKey, basicProperties: null, body: body);
        return Task.CompletedTask;
    }
    
    public void Dispose()
    {
        _channel?.Close();
        _channel?.Dispose();
        _connection?.Close();
        _connection?.Dispose();
    }
}
EOF

# TransactionService
mkdir -p src/TransactionService/Services

cat > src/TransactionService/Services/IMessagePublisher.cs << 'EOF'
namespace AjuaBank.TransactionService.Services;

public interface IMessagePublisher
{
    Task PublishAsync<T>(string routingKey, T message);
}
EOF

cat > src/TransactionService/Services/RabbitMQPublisher.cs << 'EOF'
using RabbitMQ.Client;
using System.Text;
using System.Text.Json;

namespace AjuaBank.TransactionService.Services;

public class RabbitMQPublisher : IMessagePublisher, IDisposable
{
    private readonly IConnection _connection;
    private readonly IModel _channel;
    private readonly ILogger<RabbitMQPublisher> _logger;
    
    public RabbitMQPublisher(IConfiguration configuration, ILogger<RabbitMQPublisher> logger)
    {
        _logger = logger;
        var factory = new ConnectionFactory
        {
            HostName = configuration["RabbitMQ:Host"] ?? "localhost",
            UserName = configuration["RabbitMQ:Username"] ?? "admin",
            Password = configuration["RabbitMQ:Password"] ?? "admin123",
            Port = 5672
        };
        _connection = factory.CreateConnection();
        _channel = _connection.CreateModel();
        _channel.ExchangeDeclare(exchange: "transactions", type: ExchangeType.Direct, durable: true);
        _logger.LogInformation("RabbitMQ publisher initialized for TransactionService");
    }
    
    public Task PublishAsync<T>(string routingKey, T message)
    {
        var json = JsonSerializer.Serialize(message);
        var body = Encoding.UTF8.GetBytes(json);
        _channel.BasicPublish(exchange: "transactions", routingKey: routingKey, basicProperties: null, body: body);
        return Task.CompletedTask;
    }
    
    public void Dispose()
    {
        _channel?.Close();
        _channel?.Dispose();
        _connection?.Close();
        _connection?.Dispose();
    }
}
EOF

# 3. Create basic controllers
echo "3. Creating basic controllers..."

# FraudDetectionService Controller
mkdir -p src/FraudDetectionService/Controllers
cat > src/FraudDetectionService/Controllers/FraudController.cs << 'EOF'
using Microsoft.AspNetCore.Mvc;

namespace AjuaBank.FraudDetectionService.Controllers;

[ApiController]
[Route("api/[controller]")]
public class FraudController : ControllerBase
{
    private readonly ILogger<FraudController> _logger;
    
    public FraudController(ILogger<FraudController> logger)
    {
        _logger = logger;
    }
    
    [HttpGet("health")]
    public IActionResult GetHealth()
    {
        return Ok(new { status = "healthy", service = "FraudDetectionService" });
    }
}
EOF

# 4. Update csproj files
echo "4. Updating csproj files..."

# Update FraudDetectionService.csproj to be a Web project
sed -i 's|<TargetFramework>.*</TargetFramework>|<TargetFramework>net8.0</TargetFramework>\n    <Nullable>enable</Nullable>\n    <ImplicitUsings>enable</ImplicitUsings>\n    <OutputType>Exe</OutputType>|' src/FraudDetectionService/AjuaBank.FraudDetectionService.csproj

# Add Swashbuckle reference if missing
if ! grep -q "Swashbuckle.AspNetCore" src/FraudDetectionService/AjuaBank.FraudDetectionService.csproj; then
    sed -i '/<\/ItemGroup>/i\    <PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />' src/FraudDetectionService/AjuaBank.FraudDetectionService.csproj
fi

echo ""
echo "===================================="
echo "Fixes applied!"
echo "Now try: docker-compose build"
echo "===================================="