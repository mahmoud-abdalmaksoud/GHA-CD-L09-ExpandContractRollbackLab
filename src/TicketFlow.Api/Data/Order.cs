namespace TicketFlow.Api.Data;

/// <summary>
/// Phase 2 Read-New (v2.2.0) Order entity.
/// Reads and writes ONLY FirstName and LastName.
/// Keeps nullable CustomerName column temporarily in DB (unwritten) until Phase 3 Contract (v3.0.0).
/// </summary>
public sealed class Order
{
    public int Id { get; set; }
    public string EventTitle { get; set; } = string.Empty;
    public string? CustomerName { get; set; }
    public string? FirstName { get; set; }
    public string? LastName { get; set; }
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public DateTime CreatedAtUtc { get; set; }

    public decimal CalculateTotal() => Quantity * UnitPrice;

    public string GetDisplayCustomerName() =>
        $"{FirstName ?? string.Empty} {LastName ?? string.Empty}".Trim();

    public static (string FirstName, string LastName) SplitCustomerName(string customerName)
    {
        var trimmed = (customerName ?? string.Empty).Trim();
        var spaceIndex = trimmed.IndexOf(' ');
        if (spaceIndex < 0)
        {
            return (trimmed, string.Empty);
        }

        var first = trimmed[..spaceIndex].Trim();
        var last = trimmed[(spaceIndex + 1)..].Trim();
        return (first, last);
    }
}
