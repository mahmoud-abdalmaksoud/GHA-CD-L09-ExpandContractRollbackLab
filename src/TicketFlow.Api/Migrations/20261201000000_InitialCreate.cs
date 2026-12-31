using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace TicketFlow.Api.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Orders",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    EventTitle = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    CustomerName = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    Quantity = table.Column<int>(type: "int", nullable: false),
                    UnitPrice = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Orders", x => x.Id);
                });

            migrationBuilder.InsertData(
                table: "Orders",
                columns: new[] { "Id", "CreatedAtUtc", "CustomerName", "EventTitle", "Quantity", "UnitPrice" },
                values: new object[,]
                {
                    { 1, new DateTime(2026, 12, 1, 10, 0, 0, 0, DateTimeKind.Utc), "Ahmed Hassan", "DevOps Summit Cairo 2026", 2, 120.00m },
                    { 2, new DateTime(2026, 12, 1, 11, 30, 0, 0, DateTimeKind.Utc), "Sara ElSayed", "Cloud Native Rock Concert", 1, 85.50m },
                    { 3, new DateTime(2026, 12, 1, 14, 15, 0, 0, DateTimeKind.Utc), "Omar Mahmoud", "DotNet Conf Live", 3, 60.00m }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Orders");
        }
    }
}
