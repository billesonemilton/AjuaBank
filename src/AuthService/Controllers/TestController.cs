using Microsoft.AspNetCore.Mvc;

namespace AjuaBank.AuthService.Controllers;

[ApiController]
[Route("api/[controller]")]
public class TestController : ControllerBase
{
    [HttpGet]
    public IActionResult Get() => Ok(new { 
        service = "AuthService",
        status = "running",
        version = "1.0",
        timestamp = DateTime.UtcNow
    });
    
    [HttpGet("health")]
    public IActionResult Health() => Ok("Healthy");
}
