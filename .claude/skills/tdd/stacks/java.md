# Java — TDD Stack Guide

## Test stack

- **JUnit 5** for the runner (`@Test`, `@ParameterizedTest`, `@Nested`).
- **AssertJ** for assertions: `assertThat(result).isEqualTo(...)`. Preferred over Hamcrest and JUnit assertions.
- **Mockito** for test doubles, used sparingly per the mocking discipline in the parent skill.
- **Testcontainers** for integration tests needing a real database.
- **Spring Boot Test** (`@SpringBootTest`, `@WebMvcTest`, `MockMvc`, `WebTestClient`) for HTTP-level integration tests.
- **WireMock** for mocking external HTTP services.

## Test structure example

```java
@SpringBootTest
@AutoConfigureMockMvc
class OrderSummaryControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private OrderRepository orderRepository;

    @Test
    void getSummary_noOrders_returnsZeros() throws Exception {
        mockMvc.perform(get("/api/customers/42/orders/summary"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.totalOrders").value(0))
            .andExpect(jsonPath("$.totalSpend").value(0.0))
            .andExpect(jsonPath("$.lastOrderAt").isEmpty());
    }
}
```

## The over-mocking anti-pattern (refuse to write this)

```java
// REFUSE — this test passes if the service is empty.
@Mock OrderRepository orders;
@Mock OrderMapper mapper;
@Mock CacheService cache;

@InjectMocks OrderSummaryService sut;

@Test
void getSummary_returnsExpected() {
    when(mapper.toSummary(any())).thenReturn(new OrderSummaryDto(999.0));

    var result = sut.getSummary(42);

    assertThat(result.getTotalSpend()).isEqualTo(999.0); // proves nothing
}
```

If you find yourself creating more than two `@Mock` fields, switch to a `@SpringBootTest` integration test.

## The integration test pattern (use this instead)

```java
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
class OrderSummaryIntegrationTest {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16");

    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private OrderRepository orderRepository;

    @Test
    void getSummary_realDb_aggregatesCorrectly() throws Exception {
        orderRepository.saveAll(List.of(
            new Order(42, "TYRES", new BigDecimal("200.00")),
            new Order(42, "TYRES", new BigDecimal("150.00")),
            new Order(42, "BATTERY", new BigDecimal("800.00"))
        ));

        mockMvc.perform(get("/api/customers/42/orders/summary"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.topCategory").value("TYRES"))
            .andExpect(jsonPath("$.totalSpend").value(1150.00));
    }
}
```

## Test naming

Use descriptive method names with the pattern `methodName_scenario_expectedResult`:

```java
void getSummary_noOrders_returnsZerosAndNullDates()       // good
void getSummary_cancelledOrders_excludedFromTotals()       // good
void testGetSummary1()                                     // rejected
void shouldWork()                                          // rejected
```

Use `@Nested` classes to group related scenarios:

```java
@Nested
class GetSummary {
    @Test void noOrders_returnsZeros() { ... }
    @Test void withOrders_aggregatesCorrectly() { ... }
    @Test void cancelledOrders_excludedFromTotals() { ... }
}
```

## Useful commands

```bash
# Maven
mvn test
mvn test -pl module-name                           # specific module
mvn test -Dtest="OrderSummaryTest"                  # specific class
mvn test -Dtest="OrderSummaryTest#getSummary_*"     # pattern match
mvn verify                                          # includes integration tests
mvn test -Dgroups="integration"                     # only integration tests
mvn test -DexcludedGroups="integration"             # skip integration tests
mvn jacoco:report                                   # coverage report

# Gradle
./gradlew test
./gradlew test --tests "*.OrderSummaryTest"
./gradlew integrationTest
./gradlew jacocoTestReport
```

## Project layout conventions

```
src/
├── main/java/com/example/
│   ├── controller/
│   ├── service/
│   ├── repository/
│   └── model/
└── test/java/com/example/
    ├── controller/          # @WebMvcTest or @SpringBootTest tests
    ├── service/             # unit tests (minimal mocking)
    ├── repository/          # @DataJpaTest with Testcontainers
    ├── integration/         # full @SpringBootTest integration tests
    └── testutil/
        ├── TestDataBuilder.java
        └── Fakes.java
```

- Integration tests in a separate `integration/` package or tagged with `@Tag("integration")`
- Test data builders in `testutil/` for reusable test setup
- `@TestConfiguration` classes for test-specific beans
- One test class per production class, mirroring the package structure

## Mocking rules

### Forbidden

- `@Mock` on every collaborator with `@InjectMocks` (the over-mocking trap)
- Mocking `JpaRepository` or `EntityManager` — use `@DataJpaTest` with Testcontainers
- `verify(mock, times(1)).method(...)` as the primary assertion
- Mocking internal services, mappers, or domain objects

### Allowed at true external boundaries

- **WireMock** for external HTTP APIs (payment gateways, third-party services)
- **Mockito** only for: `Clock.fixed(...)`, external notification services, file system operations
- `@MockBean` for a single external boundary in a `@SpringBootTest` — not for internal services

## Stack-specific hard rules

- JUnit 5 exclusively — no JUnit 4 `@Test` imports or `@RunWith`
- AssertJ for assertions — not Hamcrest or raw JUnit `assertEquals`
- Never mock the database — use `@DataJpaTest` with Testcontainers or H2
- `@Transactional` on integration tests for automatic rollback
- Use `@Nested` for grouping related test scenarios
- Constructor injection in production code (not field injection) — makes testing without Spring context possible
- `@DynamicPropertySource` for Testcontainers database URL injection
