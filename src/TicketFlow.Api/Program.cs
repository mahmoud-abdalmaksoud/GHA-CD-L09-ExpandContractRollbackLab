using System.Text.Json;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.EntityFrameworkCore;
using TicketFlow.Api.Contracts;
using TicketFlow.Api.Data;

var builder = WebApplication.CreateBuilder(args);

// Graceful Shutdown timeout (paired with Docker stop_grace_period: 30s and Exec Form ENTRYPOINT)
builder.Services.Configure<HostOptions>(options =>
{
    options.ShutdownTimeout = TimeSpan.FromSeconds(25);
});

var connectionString = builder.Configuration.GetConnectionString("TicketFlowDb")
    ?? throw new InvalidOperationException("ConnectionStrings:TicketFlowDb is not configured.");

builder.Services.AddDbContext<TicketFlowDbContext>(options =>
    options.UseSqlServer(connectionString, sql =>
    {
        sql.EnableRetryOnFailure(maxRetryCount: 3, maxRetryDelay: TimeSpan.FromSeconds(5), errorNumbersToAdd: null);
    }));

builder.Services.AddHealthChecks()
    .AddDbContextCheck<TicketFlowDbContext>("sqlserver", tags: ["ready"]);

var app = builder.Build();

// NOTE: Intentionally NEVER call db.Database.Migrate() on startup!
// Database migrations are executed as an explicit, backed-up, audited CD pipeline stage
// using least-privilege separation (tf_migrator for DDL, tf_app_user for DML only).

var slot = Environment.GetEnvironmentVariable("TICKETFLOW_SLOT") ?? "local";
var version = Environment.GetEnvironmentVariable("TICKETFLOW_VERSION") ?? "v1.0.0-local";
var gitSha = Environment.GetEnvironmentVariable("TICKETFLOW_GIT_SHA") ?? "dev";
var schemaPhase = Environment.GetEnvironmentVariable("TICKETFLOW_SCHEMA_PHASE") ?? "v1-baseline";

// Liveness Probe: ZERO external/DB dependencies!
app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = _ => false,
    ResponseWriter = async (ctx, report) =>
    {
        ctx.Response.ContentType = "application/json";
        await ctx.Response.WriteAsync(JsonSerializer.Serialize(new
        {
            status = report.Status.ToString(),
            probe = "live",
            slot,
            version
        }));
    }
});

// Readiness Probe: verifies SQL Server connectivity before Nginx routes traffic to this slot.
app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready"),
    ResponseWriter = async (ctx, report) =>
    {
        ctx.Response.ContentType = "application/json";
        await ctx.Response.WriteAsync(JsonSerializer.Serialize(new
        {
            status = report.Status.ToString(),
            probe = "ready",
            slot,
            version,
            schemaPhase,
            checks = report.Entries.ToDictionary(e => e.Key, e => e.Value.Status.ToString())
        }));
    }
});

app.MapGet("/api/version", () => Results.Ok(new
{
    service = "TicketFlow.Api",
    version,
    gitSha,
    slot,
    schemaPhase,
    hotfix = "fixed-order-validation",
    environment = app.Environment.EnvironmentName,
    hostname = Environment.MachineName,
    utcNow = DateTime.UtcNow
}));

app.MapGet("/api/orders", async (TicketFlowDbContext db, CancellationToken ct) =>
{
    var orders = await db.Orders
        .AsNoTracking()
        .OrderByDescending(o => o.Id)
        .Take(50)
        .ToListAsync(ct);

    return Results.Ok(orders.Select(o => new OrderResponse(
        o.Id,
        o.EventTitle,
        o.GetDisplayCustomerName(),
        o.Quantity,
        o.UnitPrice,
        o.CalculateTotal(),
        o.CreatedAtUtc,
        slot,
        version,
        o.FirstName,
        o.LastName
    )));
});

app.MapGet("/api/orders/count", async (TicketFlowDbContext db, CancellationToken ct) =>
{
    var count = await db.Orders.CountAsync(ct);
    var latestId = await db.Orders.OrderByDescending(o => o.Id).Select(o => (int?)o.Id).FirstOrDefaultAsync(ct);
    return Results.Ok(new
    {
        count,
        latestOrderId = latestId ?? 0,
        slot,
        version
    });
});

app.MapGet("/api/orders/{id:int}", async (int id, TicketFlowDbContext db, CancellationToken ct) =>
{
    var order = await db.Orders.AsNoTracking().FirstOrDefaultAsync(o => o.Id == id, ct);
    if (order is null) return Results.NotFound();

    return Results.Ok(new OrderResponse(
        order.Id,
        order.EventTitle,
        order.GetDisplayCustomerName(),
        order.Quantity,
        order.UnitPrice,
        order.CalculateTotal(),
        order.CreatedAtUtc,
        slot,
        version,
        order.FirstName,
        order.LastName
    ));
});

// Phase 1 Expand + Dual-Write (v2.0.0):
//   Populates BOTH CustomerName AND (FirstName, LastName)
//   so that rolling back to v1.0.0 loses ZERO orders and causes ZERO NullReferenceExceptions.
app.MapPost("/api/orders", async (CreateOrderRequest req, TicketFlowDbContext db, CancellationToken ct) =>
{
    if (string.IsNullOrWhiteSpace(req.EventTitle) || string.IsNullOrWhiteSpace(req.CustomerName))
        return Results.BadRequest(new { error = "EventTitle and CustomerName are required." });

    if (req.Quantity is < 1 or > 50 || req.UnitPrice <= 0)
        return Results.BadRequest(new { error = "Quantity must be between 1 and 50 and UnitPrice > 0." });

    var fullName = req.CustomerName.Trim();
    var (firstName, lastName) = Order.SplitCustomerName(fullName);

    var order = new Order
    {
        EventTitle = req.EventTitle.Trim(),
        FirstName = firstName,
        LastName = lastName,
        Quantity = req.Quantity,
        UnitPrice = req.UnitPrice,
        CreatedAtUtc = DateTime.UtcNow
    };

    db.Orders.Add(order);
    await db.SaveChangesAsync(ct);

    var response = new OrderResponse(
        order.Id,
        order.EventTitle,
        order.GetDisplayCustomerName(),
        order.Quantity,
        order.UnitPrice,
        order.CalculateTotal(),
        order.CreatedAtUtc,
        slot,
        version,
        order.FirstName,
        order.LastName
    );

    return Results.Created($"/api/orders/{order.Id}", response);
});

app.Run();
