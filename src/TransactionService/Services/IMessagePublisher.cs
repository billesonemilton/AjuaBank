namespace AjuaBank.TransactionService.Services;

public interface IMessagePublisher
{
    Task PublishAsync<T>(string routingKey, T message);
}
