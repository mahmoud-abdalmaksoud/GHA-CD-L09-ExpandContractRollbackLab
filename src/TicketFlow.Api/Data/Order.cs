namespace TicketFlow.Api.Data;

/// <summary>
/// Baseline v1.0.0 Order entity.
/// Stores buyer name in a single column: CustomerName.
///
/// TODO (Milestone 1 - Phase 1 Expand / v2.0.0):
///   Add nullable FirstName and LastName properties WITHOUT removing or renaming CustomerName.
///   Ensure dual-write keeps CustomerName populated so rollback to v1.0.0 loses ZERO rows.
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
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public DateTime CreatedAtUtc { get; set; }

    public decimal CalculateTotal() => Quantity * UnitPrice;
}
