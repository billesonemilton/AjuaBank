namespace AjuaBank.Shared.Contracts;

public class TransactionRequest
{
    public string FromAccount { get; set; } = string.Empty;
    public string ToAccount { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "USD";
    public string Description { get; set; } = string.Empty;
    public string TransactionType { get; set; } = "Transfer";
}

public class TransactionResponse
{
    public Guid TransactionId { get; set; }
    public string FromAccount { get; set; } = string.Empty;
    public string ToAccount { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "USD";
    public DateTime Timestamp { get; set; }
    public string Status { get; set; } = "Pending";
    public string Description { get; set; } = string.Empty;
    public decimal FraudScore { get; set; }
    public bool IsSuspicious { get; set; }
}

public class Account
{
    public string AccountNumber { get; set; } = string.Empty;
    public string AccountHolder { get; set; } = string.Empty;
    public string AccountType { get; set; } = "Savings";
    public decimal Balance { get; set; }
    public string Currency { get; set; } = "USD";
    public DateTime CreatedAt { get; set; }
    public bool IsActive { get; set; } = true;
}