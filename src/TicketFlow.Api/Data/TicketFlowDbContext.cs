using Microsoft.EntityFrameworkCore;

namespace TicketFlow.Api.Data;

public sealed class TicketFlowDbContext(DbContextOptions<TicketFlowDbContext> options) : DbContext(options)
{
    public DbSet<Order> Orders => Set<Order>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Order>(entity =>
        {
            entity.ToTable("Orders");
            entity.HasKey(o => o.Id);

            entity.Property(o => o.EventTitle)
                .IsRequired()
                .HasMaxLength(200);

            entity.Property(o => o.CustomerName)
                .IsRequired(false)
                .HasMaxLength(200);

            entity.Property(o => o.FirstName)
                .HasMaxLength(100);

            entity.Property(o => o.LastName)
                .HasMaxLength(100);

            entity.Property(o => o.Quantity)
                .IsRequired();

            entity.Property(o => o.UnitPrice)
                .HasPrecision(18, 2);

            entity.Property(o => o.CreatedAtUtc)
                .IsRequired();

            // Baseline seed orders so Staging and Production start with realistic rows
            entity.HasData(
                new Order
                {
                    Id = 1,
                    EventTitle = "DevOps Summit Cairo 2026",
                    CustomerName = "Ahmed Hassan",
                    Quantity = 2,
                    UnitPrice = 120.00m,
                    CreatedAtUtc = new DateTime(2026, 12, 1, 10, 0, 0, DateTimeKind.Utc)
                },
                new Order
                {
                    Id = 2,
                    EventTitle = "Cloud Native Rock Concert",
                    CustomerName = "Sara ElSayed",
                    Quantity = 1,
                    UnitPrice = 85.50m,
                    CreatedAtUtc = new DateTime(2026, 12, 1, 11, 30, 0, DateTimeKind.Utc)
                },
                new Order
                {
                    Id = 3,
                    EventTitle = "DotNet Conf Live",
                    CustomerName = "Omar Mahmoud",
                    Quantity = 3,
                    UnitPrice = 60.00m,
                    CreatedAtUtc = new DateTime(2026, 12, 1, 14, 15, 0, DateTimeKind.Utc)
                }
            );
        });
    }
}
