using AjuaBank.Shared.Contracts;
using AjuaBank.Shared.Events;
using AjuaBank.TransactionService.Data;
using AjuaBank.TransactionService.Models;
using AjuaBank.TransactionService.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AjuaBank.TransactionService.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TransactionsController : ControllerBase
{
    private readonly TransactionDbContext _context;
    private readonly IMessagePublisher _messagePublisher;
    private readonly ILogger<TransactionsController> _logger;
    
    public TransactionsController(
        TransactionDbContext context,
        IMessagePublisher messagePublisher,
        ILogger<TransactionsController> logger)
    {
        _context = context;
        _messagePublisher = messagePublisher;
        _logger = logger;
    }
    
    [HttpPost]
    public async Task<IActionResult> CreateTransaction([FromBody] TransactionRequest request)
    {
        // For now, just create a transaction without validation
        var transaction = new Transaction
        {
            Id = Guid.NewGuid(),
            FromAccount = request.FromAccount,
            ToAccount = request.ToAccount,
            Amount = request.Amount,
            Currency = request.Currency,
            Description = request.Description,
            TransactionType = request.TransactionType,
            Status = "Pending",
            CreatedAt = DateTime.UtcNow,
            UserId = User.Identity?.Name ?? "Unknown"
        };
        
        _context.Transactions.Add(transaction);
        await _context.SaveChangesAsync();
        
        // Publish event for fraud detection
        var @event = new TransactionCreatedEvent
        {
            TransactionId = transaction.Id,
            FromAccount = transaction.FromAccount,
            ToAccount = transaction.ToAccount,
            Amount = transaction.Amount,
            Currency = transaction.Currency,
            Timestamp = transaction.CreatedAt,
            TransactionType = transaction.TransactionType,
            Description = transaction.Description,
            UserId = transaction.UserId,
            IpAddress = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "Unknown",
            DeviceInfo = Request.Headers.UserAgent.ToString()
        };
        
        await _messagePublisher.PublishAsync("created", @event);
        
        _logger.LogInformation("Transaction {TransactionId} created", transaction.Id);
        
        return Ok(new TransactionResponse
        {
            TransactionId = transaction.Id,
            FromAccount = transaction.FromAccount,
            ToAccount = transaction.ToAccount,
            Amount = transaction.Amount,
            Currency = transaction.Currency,
            Timestamp = transaction.CreatedAt,
            Status = transaction.Status,
            Description = transaction.Description
        });
    }
    
    [HttpGet]
    public async Task<IActionResult> GetTransactions([FromQuery] string? accountNumber)
    {
        IQueryable<Transaction> query = _context.Transactions;
        
        if (!string.IsNullOrEmpty(accountNumber))
        {
            query = query.Where(t => t.FromAccount == accountNumber || t.ToAccount == accountNumber);
        }
        
        var transactions = await query
            .OrderByDescending(t => t.CreatedAt)
            .Take(50)
            .ToListAsync();
            
        return Ok(transactions);
    }
    
    [HttpGet("{id}")]
    public async Task<IActionResult> GetTransaction(Guid id)
    {
        var transaction = await _context.Transactions.FindAsync(id);
        
        if (transaction == null)
            return NotFound();
            
        return Ok(transaction);
    }
    
    [HttpPost("seed")]
    public async Task<IActionResult> SeedData()
    {
        // Seed some accounts
        var accounts = new List<Models.Account>
        {
            new Models.Account { Id = Guid.NewGuid(), AccountNumber = "ACC001", AccountHolder = "John Doe", Balance = 10000.00m },
            new Models.Account { Id = Guid.NewGuid(), AccountNumber = "ACC002", AccountHolder = "Jane Smith", Balance = 5000.00m },
            new Models.Account { Id = Guid.NewGuid(), AccountNumber = "ACC003", AccountHolder = "Business Corp", Balance = 50000.00m }
        };
        
        _context.Accounts.AddRange(accounts);
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Data seeded", accounts = accounts.Count });
    }
}
