namespace TicketFlow.Api.Data;

/// <summary>
/// Phase 1 Expand (v2.0.0) Order entity.
/// Keeps CustomerName intact for N / N-1 coexistence with v1.0.0,
/// while adding nullable FirstName and LastName for dual-write and safe rollback.
///
/// TODO (Milestone 3 - Phase 3 Contract / v3.0.0):
///   Only after v2.2.0 stops reading/writing CustomerName and zero v1/v2.0 containers exist,
///   remove CustomerName via an approved Contract migration.
/// </summary>
public sealed class Order
{
    public int Id { get; set; }
    public string EventTitle { get; set; } = string.Empty;
    public string CustomerName { get; set; } = string.Empty;
    public string? FirstName { get; set; }
    public string? LastName { get; set; }
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public DateTime CreatedAtUtc { get; set; }

    public decimal CalculateTotal() => Quantity * UnitPrice;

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
