namespace AjuaBank.Shared.Events;

public class TransactionCreatedEvent
{
    public Guid TransactionId { get; set; }
    public string FromAccount { get; set; } = string.Empty;
    public string ToAccount { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "USD";
    public DateTime Timestamp { get; set; }
    public string TransactionType { get; set; } = "Transfer";
    public string Description { get; set; } = string.Empty;
    public string UserId { get; set; } = string.Empty;
    public string IpAddress { get; set; } = string.Empty;
    public string DeviceInfo { get; set; } = string.Empty;
}

public class FraudScoreCalculatedEvent
{
    public Guid TransactionId { get; set; }
    public decimal FraudScore { get; set; }
    public bool IsSuspicious { get; set; }
    public List<string> RiskFactors { get; set; } = new();
    public DateTime Timestamp { get; set; }
}