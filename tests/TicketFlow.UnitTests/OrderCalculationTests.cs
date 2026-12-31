using TicketFlow.Api.Data;
using Xunit;

namespace TicketFlow.UnitTests;

public sealed class OrderCalculationTests
{
    [Theory]
    [InlineData(1, 100.00, 100.00)]
    [InlineData(3, 60.00, 180.00)]
    [InlineData(2, 85.50, 171.00)]
    public void CalculateTotal_ReturnsQuantityTimesUnitPrice(int quantity, decimal unitPrice, decimal expected)
    {
        var order = new Order
        {
            EventTitle = "Test Event",
            CustomerName = "Test Buyer",
            Quantity = quantity,
            UnitPrice = unitPrice
        };

        Assert.Equal(expected, order.CalculateTotal());
    }

    [Fact]
    public void Order_BaselineV1_PreservesCustomerName()
    {
        var order = new Order
        {
            EventTitle = "DevOps Summit",
            CustomerName = "Ahmed Hassan",
            Quantity = 2,
            UnitPrice = 120.00m
        };

        Assert.Equal("Ahmed Hassan", order.CustomerName);
    }
}
