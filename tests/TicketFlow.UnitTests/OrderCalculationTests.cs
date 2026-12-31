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
    public void HotfixV201_DualWritePreservesAllThreeNameFields()
    {
        var fullName = "Mona Ali Hassan";
        var (firstName, lastName) = Order.SplitCustomerName(fullName);
        var order = new Order
        {
            EventTitle = "Hotfix Verification",
            CustomerName = fullName,
            FirstName = firstName,
            LastName = lastName,
            Quantity = 2,
            UnitPrice = 75.00m
        };

        Assert.Equal("Mona Ali Hassan", order.CustomerName);
        Assert.Equal("Mona", order.FirstName);
        Assert.Equal("Ali Hassan", order.LastName);
        Assert.Equal(150.00m, order.CalculateTotal());
    }

    [Fact]
    public void ReadNewV220_ComputesDisplayNameFromFirstAndLastName()
    {
        var order = new Order
        {
            EventTitle = "Read-New Verification",
            CustomerName = null,
            FirstName = "Sara",
            LastName = "ElSayed",
            Quantity = 1,
            UnitPrice = 85.50m
        };

        Assert.Equal("Sara ElSayed", order.GetDisplayCustomerName());
    }
}
