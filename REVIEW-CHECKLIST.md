# Rubric evidence — target 10 marks per row

| Review / criterion | Implementation and evidence to demonstrate |
|---|---|
| R1 microservices / discovery | Six modules, Eureka registrations, lb:// routes, health endpoints; show five UP clients. |
| R1 REST API | 30 mappings across Auth/Book/Borrow/Fine; DTO validation, 201/200/400/401/403/404/409 responses and existing exception handlers; run verify_api.py. |
| R1 security | JWT generation, expiry/issuer validation, BCrypt, role checks, gateway header stripping, protected downstream endpoints; demonstrate missing/invalid tokens and USER denied admin writes. |
| R1 database | JPA repositories, stock locking, transactions and ownership queries; IDs connect resources across service boundaries rather than cross-service JPA relations. Show MySQL tables and stock changes. |
| R1 team / code management | Real team task allocation, meaningful GitHub commits, branches, PRs and individual contributions must be supplied by the team; cannot be generated as proof. |
| R2 modular implementation | Eureka registration, explicit gateway/Feign load balancing dependencies, existing exception handling, common versions. |
| R2 JWT | Login and validation, existing JwtServiceTest and gateway security tests, OpenAPI bearer scheme. Demonstrate expired token using existing unit tests. |
| R2 gateway integration | Gateway routes, Feign, circuit breaker, compensation and pending fine reconciliation; use live script and second book instance demo. |
| R2 testing | Existing JUnit/AssertJ/Spring Boot Test classes retained; verify_api.py adds HTTP-level contract and workflow assertions. No claim of formal consumer-driven contract framework or measured coverage. |
| R2 assigned tasks | Compare actual Review 1 task list against implemented features; task list was not supplied. Show real commits and demonstration results. |

## Load balancing demo
After healthy primary services, start a second book-service instance with `java -jar book-service/target/book-service-0.0.1-SNAPSHOT.jar --server.port=8092` from an environment with matching DB and gateway credentials. Wait until Eureka lists both instances. Use ADMIN or USER token and execute GET /books/instance multiple times from Gateway Swagger; record alternating instance IDs/ports. Stop the second instance afterwards. Do not modify database concurrently outside the demonstration.

## Evidence and limitations
Build, unit test execution and live HTTP checks are NOT verified here because Maven is absent and dependency download failed DNS resolution. No fabricated test output, coverage percentage, marks, GitHub contributions or task completion. Existing distributed workflows are not an exactly-once distributed transaction: crashes and concurrent return requests can require reconciliation. Inspect failures before deployment. Original code uses shared MySQL schema by default; service-specific schemas can be configured through each service's DB_URL. The provided rubric does not specify actual Review 1 task assignments. Full marks depend on examiner and real demonstration.
