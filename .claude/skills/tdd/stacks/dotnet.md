# .NET / C# — TDD Stack Guide

## Test stack

- **xUnit** for the runner (`[Fact]`, `[Theory]`).
- **FluentAssertions** for assertions: `result.Should().Be(...)`. Mandatory — do not use raw `Assert`.
- **Moq** for test doubles, used sparingly per the mocking discipline in the parent skill.
- **Testcontainers** for integration tests that need a real database.
- **WebApplicationFactory\<Program\>** for HTTP-level integration tests.

## Test structure example

```csharp
public class OrderSummaryServiceTests
{
    private readonly Mock<IOrderRepository> _orders = new();
    private readonly OrderSummaryService _sut;

    public OrderSummaryServiceTests() =>
        _sut = new OrderSummaryService(_orders.Object);

    [Fact]
    public async Task GetSummary_NoOrders_ReturnsZerosAndNullDates()
    {
        _orders.Setup(o => o.GetByCustomerAsync(42, default))
               .ReturnsAsync(new List<Order>());

        var result = await _sut.GetSummaryAsync(42, default);

        result.TotalOrders.Should().Be(0);
        result.TotalSpend.Should().Be(0m);
        result.LastOrderAt.Should().BeNull();
    }
}
```

## The over-mocking anti-pattern (refuse to write this)

```csharp
// REFUSE — this test passes if the service is empty.
var orders = new Mock<IOrderRepository>();
var mapper = new Mock<IOrderMapper>();
var cache  = new Mock<ICache>();

mapper.Setup(m => m.ToSummary(It.IsAny<List<Order>>()))
      .Returns(new OrderSummaryDto { TotalSpend = 999m });

var sut = new OrderSummaryService(orders.Object, mapper.Object, cache.Object);
var result = await sut.GetSummaryAsync(42);

result.TotalSpend.Should().Be(999m); // proves nothing
```

If you find yourself reaching for this pattern, switch to an integration test instead.

## The integration test pattern (use this instead)

```csharp
// Replace TestWebApplicationFactory with your project's WebApplicationFactory subclass.
public class OrderSummaryIntegrationTests : IClassFixture<TestWebApplicationFactory>
{
    private readonly HttpClient _http;
    private readonly TestWebApplicationFactory _factory;

    public OrderSummaryIntegrationTests(TestWebApplicationFactory factory)
    {
        _factory = factory;
        _http = factory.CreateClient();
    }

    [Fact]
    public async Task GetSummary_RealDb_AggregatesCorrectly()
    {
        await _factory.SeedOrdersAsync(customerId: 42, new[]
        {
            (Category: "TYRES",   TotalEur: 200m),
            (Category: "TYRES",   TotalEur: 150m),
            (Category: "BATTERY", TotalEur: 800m),
        });

        var dto = await _http.GetFromJsonAsync<OrderSummaryDto>(
            "/api/customers/42/orders/summary"
        );

        dto.Should().NotBeNull();
        dto!.TopCategory.Should().Be("TYRES");
        dto.TotalSpend.Should().Be(1150m);
    }
}
```

## Test naming

`Method_Scenario_ExpectedResult`

Examples:
- `GetSummary_NoOrders_ReturnsZerosAndNullDates` ✓
- `GetSummary_Test1` ✗
- `ShouldWork` ✗

## Useful commands

```bash
dotnet test
dotnet test --filter "Category!=Integration"
dotnet test --filter "Category=Integration"
dotnet test --collect:"XPlat Code Coverage"
```

## Project layout conventions

- Test projects typically live in `tests/` alongside `src/`
- Integration tests marked with `[Trait("Category", "Integration")]`
- Test data builders in a `Builders/` directory within the test project
- One test class per system-under-test class

## Stack-specific hard rules

- FluentAssertions required (not raw `Assert`)
- Never mock `DbContext` — use Testcontainers or SQLite in-memory
- `CancellationToken` on async test methods that call async code
- File-scoped namespaces in test files
- Record types for test DTOs
