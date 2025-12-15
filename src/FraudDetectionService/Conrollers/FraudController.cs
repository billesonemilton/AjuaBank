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
    
    [HttpGet("stats")]
    public IActionResult GetStats()
    {
        return Ok(new
        {
            service = "Fraud Detection",
            version = "1.0",
            aiModel = "Active",
            processedTransactions = 0 // Will be updated when events are processed
        });
    }
}