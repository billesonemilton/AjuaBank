#!/bin/bash

echo "Fixing TransactionService build errors..."
echo "========================================="

# Create required directories
echo "1. Creating directories..."
mkdir -p src/TransactionService/{Data,Models,Services}

# Create Models
echo "2. Creating Transaction models..."
cat > src/TransactionService/Models/Transaction.cs << 'EOF'
namespace AjuaBank.TransactionService.Models;

public class Transaction
{
    public Guid Id { get; set; }
    public string FromAccount { get; set; } = string.Empty;
    public string ToAccount { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "USD";
    public string Description { get; set; } = string.Empty;
    public string TransactionType { get; set; } = "Transfer";
    public string Status { get; set; } = "Pending";
    public decimal? FraudScore { get; set; }
    public bool? IsSuspicious { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
    public string UserId { get; set; } = string.Empty;
}

public class Account
{
    public Guid Id { get; set; }
    public string AccountNumber { get; set; } = string.Empty;
    public string AccountHolder { get; set; } = string.Empty;
    public string AccountType { get; set; } = "Savings";
    public decimal Balance { get; set; }
    public string Currency { get; set; } = "USD";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public bool IsActive { get; set; } = true;
}
EOF

# Create DbContext
echo "3. Creating TransactionDbContext..."
cat > src/TransactionService/Data/TransactionDbContext.cs << 'EOF'
using AjuaBank.TransactionService.Models;
using Microsoft.EntityFrameworkCore;

namespace AjuaBank.TransactionService.Data;

public class TransactionDbContext : DbContext
{
    public TransactionDbContext(DbContextOptions<TransactionDbContext> options) 
        : base(options)
    {
    }
    
    public DbSet<Transaction> Transactions { get; set; }
    public DbSet<Account> Accounts { get; set; }
    
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        
        modelBuilder.Entity<Transaction>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Amount).HasPrecision(18, 2);
            entity.HasIndex(e => e.FromAccount);
            entity.HasIndex(e => e.ToAccount);
            entity.HasIndex(e => e.CreatedAt);
            entity.HasIndex(e => e.Status);
        });
        
        modelBuilder.Entity<Account>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.HasIndex(e => e.AccountNumber).IsUnique();
            entity.Property(e => e.Balance).HasPrecision(18, 2);
        });
    }
}
EOF

# Create IMessagePublisher
echo "4. Creating IMessagePublisher interface..."
cat > src/TransactionService/Services/IMessagePublisher.cs << 'EOF'
namespace AjuaBank.TransactionService.Services;

public interface IMessagePublisher
{
    Task PublishAsync<T>(string routingKey, T message);
}
EOF

# Create RabbitMQPublisher
echo "5. Creating RabbitMQPublisher implementation..."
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
            Password = configuration["RabbitMQ:Password"] ?? "admin123"
        };
        _connection = factory.CreateConnection();
        _channel = _connection.CreateModel();
        _channel.ExchangeDeclare(exchange: "transactions", type: ExchangeType.Direct, durable: true);
        _logger.LogInformation("RabbitMQ publisher initialized");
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

# Update Program.cs
echo "6. Updating Program.cs..."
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

# Create appsettings.json
echo "7. Creating appsettings.json..."
cat > src/TransactionService/appsettings.json << 'EOF'
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning",
      "Microsoft.EntityFrameworkCore": "Warning"
    }
  },
  "AllowedHosts": "*",
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Database=transactiondb;Username=postgres;Password=Password123!"
  },
  "RabbitMQ": {
    "Host": "localhost",
    "Username": "admin",
    "Password": "admin123"
  }
}
EOF

echo ""
echo "========================================="
echo "TransactionService files created!"
echo "Now run: docker-compose build transactionservice"
echo "========================================="