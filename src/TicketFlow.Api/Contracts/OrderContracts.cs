using System.ComponentModel.DataAnnotations;

namespace TicketFlow.Api.Contracts;

public sealed record CreateOrderRequest(
    [property: Required, StringLength(200, MinimumLength = 2)] string EventTitle,
    [property: Required, StringLength(200, MinimumLength = 2)] string CustomerName,
    [property: Range(1, 50)] int Quantity,
    [property: Range(0.01, 100000)] decimal UnitPrice
);

public sealed record OrderResponse(
    int Id,
    string EventTitle,
    string CustomerName,
    int Quantity,
    decimal UnitPrice,
    decimal TotalAmount,
    DateTime CreatedAtUtc,
    string ServedBySlot,
    string ServedByVersion,
    string? FirstName = null,
    string? LastName = null
);
