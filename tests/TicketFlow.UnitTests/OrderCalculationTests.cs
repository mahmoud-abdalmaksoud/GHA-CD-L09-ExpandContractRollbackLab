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
            FirstName = "Test",
            LastName = "Buyer",
            Quantity = quantity,
            UnitPrice = unitPrice
        };

        Assert.Equal(expected, order.CalculateTotal());
    }

    [Fact]
    public void Order_ContractV300_DisplayNameUsesFirstAndLastName()
    {
        var order = new Order
        {
            EventTitle = "DevOps Summit",
            FirstName = "Ahmed",
            LastName = "Hassan",
            Quantity = 2,
            UnitPrice = 120.00m
        };

        Assert.Equal("Ahmed Hassan", order.GetDisplayCustomerName());
    }

    [Theory]
    [InlineData("Ahmed Hassan", "Ahmed", "Hassan")]
    [InlineData("Madonna", "Madonna", "")]
    [InlineData("Ahmed Mohamed Hassan", "Ahmed", "Mohamed Hassan")]
    [InlineData("  Omar   El Sayed  ", "Omar", "El Sayed")]
    public void SplitCustomerName_HandlesSingleTwoAndMultiWordNames(
        string customerName,
        string expectedFirstName,
        string expectedLastName)
    {
        var (firstName, lastName) = Order.SplitCustomerName(customerName);

        Assert.Equal(expectedFirstName, firstName);
        Assert.Equal(expectedLastName, lastName);
    }

    [Fact]
    public void ContractV300_SingleWordDisplayNameHasNoTrailingSpace()
    {
        var (firstName, lastName) = Order.SplitCustomerName("Madonna");
        var order = new Order
        {
            EventTitle = "Contract Verification",
            FirstName = firstName,
            LastName = lastName,
            Quantity = 1,
            UnitPrice = 50.00m
        };

        Assert.Equal("Madonna", order.GetDisplayCustomerName());
    }
}
