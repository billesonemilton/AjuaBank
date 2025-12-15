using Microsoft.AspNetCore.Mvc;

namespace AjuaBank.TransactionService.Controllers;

[ApiController]
[Route("api/[controller]")]
public class TestController : ControllerBase
{
    [HttpGet]
    public IActionResult Get() => Ok(new { 
        service = "TransactionService",
        status = "running",
        version = "1.0",
        timestamp = DateTime.UtcNow,
        features = new[] { "Create Transaction", "List Transactions" }
    });
    
    [HttpGet("health")]
    public IActionResult Health() => Ok("Healthy");
    
    [HttpGet("mock-transaction")]
    public IActionResult MockTransaction() => Ok(new {
        transactionId = Guid.NewGuid(),
        fromAccount = "ACC001",
        toAccount = "ACC002",
        amount = 250.75,
        currency = "USD",
        status = "Completed",
        timestamp = DateTime.UtcNow
    });
}
