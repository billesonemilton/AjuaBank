using AjuaBank.AuthService.Data;
using AjuaBank.AuthService.Models;
using AjuaBank.TransactionService.Data;
using AjuaBank.TransactionService.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

Console.WriteLine("Starting AjuaBank Seed Data...");

// Setup service collection
var services = new ServiceCollection();

// Configure Auth DbContext
services.AddDbContext<AuthDbContext>(options =>
    options.UseNpgsql("Host=localhost;Database=authdb;Username=postgres;Password=Password123!"));

// Configure Transaction DbContext
services.AddDbContext<TransactionDbContext>(options =>
    options.UseNpgsql("Host=localhost;Database=transactiondb;Username=postgres;Password=Password123!"));

var serviceProvider = services.BuildServiceProvider();

try
{
    await SeedAuthData(serviceProvider);
    await SeedTransactionData(serviceProvider);
    
    Console.WriteLine("Seed data completed successfully!");
}
catch (Exception ex)
{
    Console.WriteLine($"Error seeding data: {ex.Message}");
    Console.WriteLine(ex.StackTrace);
}

static async Task SeedAuthData(IServiceProvider serviceProvider)
{
    using var scope = serviceProvider.CreateScope();
    var authContext = scope.ServiceProvider.GetRequiredService<AuthDbContext>();
    
    // Create database if not exists
    await authContext.Database.EnsureDeletedAsync();
    await authContext.Database.EnsureCreatedAsync();
    
    // Seed admin user
    var adminUser = new User
    {
        Id = Guid.NewGuid(),
        Email = "admin@ajuabank.com",
        PasswordHash = BCrypt.Net.BCrypt.HashPassword("Admin123!"),
        FullName = "System Administrator",
        Role = "Admin",
        IsActive = true,
        CreatedAt = DateTime.UtcNow
    };
    
    // Seed regular users
    var users = new List<User>
    {
        adminUser,
        new User
        {
            Id = Guid.NewGuid(),
            Email = "john.doe@example.com",
            PasswordHash = BCrypt.Net.BCrypt.HashPassword("Password123!"),
            FullName = "John Doe",
            Role = "Customer",
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        },
        new User
        {
            Id = Guid.NewGuid(),
            Email = "jane.smith@example.com",
            PasswordHash = BCrypt.Net.BCrypt.HashPassword("Password123!"),
            FullName = "Jane Smith",
            Role = "Customer",
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        },
        new User
        {
            Id = Guid.NewGuid(),
            Email = "fraud.analyst@ajuabank.com",
            PasswordHash = BCrypt.Net.BCrypt.HashPassword("Analyst123!"),
            FullName = "Fraud Analyst",
            Role = "Analyst",
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        }
    };
    
    await authContext.Users.AddRangeAsync(users);
    await authContext.SaveChangesAsync();
    
    Console.WriteLine($"Seeded {users.Count} users to auth database");
}

static async Task SeedTransactionData(IServiceProvider serviceProvider)
{
    using var scope = serviceProvider.CreateScope();
    var transactionContext = scope.ServiceProvider.GetRequiredService<TransactionDbContext>();
    
    // Create database if not exists
    await transactionContext.Database.EnsureDeletedAsync();
    await transactionContext.Database.EnsureCreatedAsync();
    
    // Seed accounts
    var accounts = new List<Account>
    {
        new Account
        {
            Id = Guid.NewGuid(),
            AccountNumber = "US123456",
            AccountHolder = "John Doe",
            AccountType = "Savings",
            Balance = 10000.00m,
            Currency = "USD",
            CreatedAt = DateTime.UtcNow.AddMonths(-6),
            IsActive = true
        },
        new Account
        {
            Id = Guid.NewGuid(),
            AccountNumber = "US654321",
            AccountHolder = "Jane Smith",
            AccountType = "Checking",
            Balance = 5000.00m,
            Currency = "USD",
            CreatedAt = DateTime.UtcNow.AddMonths(-3),
            IsActive = true
        },
        new Account
        {
            Id = Guid.NewGuid(),
            AccountNumber = "US789012",
            AccountHolder = "Business Corp",
            AccountType = "Business",
            Balance = 50000.00m,
            Currency = "USD",
            CreatedAt = DateTime.UtcNow.AddYears(-1),
            IsActive = true
        },
        new Account
        {
            Id = Guid.NewGuid(),
            AccountNumber = "FR456789",
            AccountHolder = "International Client",
            AccountType = "Foreign",
            Balance = 15000.00m,
            Currency = "EUR",
            CreatedAt = DateTime.UtcNow.AddMonths(-9),
            IsActive = true
        }
    };
    
    await transactionContext.Accounts.AddRangeAsync(accounts);
    await transactionContext.SaveChangesAsync();
    
    // Seed sample transactions
    var transactions = new List<Models.Transaction>();
    var random = new Random();
    
    for (int i = 0; i < 100; i++)
    {
        var fromAccount = accounts[random.Next(0, accounts.Count)];
        var toAccount = accounts[random.Next(0, accounts.Count)];
        
        // Make sure we're not transferring to the same account
        while (toAccount.AccountNumber == fromAccount.AccountNumber)
        {
            toAccount = accounts[random.Next(0, accounts.Count)];
        }
        
        var amount = random.Next(10, 5000);
        var isSuspicious = random.Next(0, 20) == 0; // 5% chance
        
        var transaction = new Models.Transaction
        {
            Id = Guid.NewGuid(),
            FromAccount = fromAccount.AccountNumber,
            ToAccount = toAccount.AccountNumber,
            Amount = amount,
            Currency = "USD",
            Description = $"Transaction #{i + 1000} - {GetRandomDescription()}",
            TransactionType = GetRandomTransactionType(),
            Status = GetRandomStatus(),
            FraudScore = isSuspicious ? random.Next(70, 100) : random.Next(0, 30),
            IsSuspicious = isSuspicious,
            CreatedAt = DateTime.UtcNow.AddHours(-random.Next(0, 720)), // Up to 30 days ago
            UserId = "john.doe@example.com"
        };
        
        transactions.Add(transaction);
    }
    
    await transactionContext.Transactions.AddRangeAsync(transactions);
    await transactionContext.SaveChangesAsync();
    
    Console.WriteLine($"Seeded {accounts.Count} accounts and {transactions.Count} transactions");
}

static string GetRandomDescription()
{
    var descriptions = new[]
    {
        "Grocery shopping",
        "Online purchase",
        "Bill payment",
        "Salary deposit",
        "Restaurant",
        "Utility bill",
        "Investment",
        "Cash withdrawal",
        "International transfer",
        "Loan payment"
    };
    
    return descriptions[new Random().Next(0, descriptions.Length)];
}

static string GetRandomTransactionType()
{
    var types = new[] { "Transfer", "Withdrawal", "Deposit", "Payment", "Purchase" };
    return types[new Random().Next(0, types.Length)];
}

static string GetRandomStatus()
{
    var statuses = new[] { "Completed", "Pending", "Failed", "Suspicious" };
    return statuses[new Random().Next(0, statuses.Length)];
}