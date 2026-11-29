# Archivalia Digital Library — Review 1 and 2 preparation

This is a patched copy of the uploaded source, not a certified passing build. All six original library modules are retained. Java 21, Spring Boot 4.0.3, Spring Cloud 2025.1.1 and Springdoc 3.0.2 are the selected baseline; actual dependency resolution must be checked. Maven Central was unreachable in the editing environment. Original Git history and generated target files are intentionally excluded.

## Windows quick start
1. Install JDK 21, MySQL and Python 3; verify `java -version` and `py --version`. Maven wrapper requires internet on first run.
2. Execute `setup.sql` in MySQL Workbench. Prefer a disposable database for demonstrations. If using an existing schema, back it up first. Configure DB_USERNAME and DB_PASSWORD as environment variables (no personal password is shipped). Default DB URL is `jdbc:mysql://localhost:3306/sosbackend`. Local demo admin is `admin` / `Admin@12345` on a fresh database; existing admin accounts are not reset.
3. Run `build-all.cmd` from CMD. All tests must pass. Do not skip failed tests. Alternatively import root and modules using STS Existing Maven Projects, configure JDK 21 and Maven Update.
4. In PowerShell run `powershell -ExecutionPolicy Bypass -File .\start-local.ps1` (launches six JARs, writes logs and checks health). Or start the modules in STS in the order Eureka, Auth, Book, Fine, Borrow, Gateway. For STS set DB_PASSWORD in each business service's Run Configuration environment.
5. Check Eureka: http://localhost:8761/ ; five client registrations. Swagger: http://localhost:8080/swagger-ui.html ; select Auth, Book, Borrow or Fine. Login, copy JWT, select Authorize and paste token without Bearer. All business calls should go through Gateway, not direct service Swagger.
6. Once all four OpenAPI documents are available, run `py verify_api.py`. It checks all 30 library route mappings plus negative cases and cross-service stock/fine assertions. It writes to the database and cleans up its successful demo books, borrows and fines; test accounts remain, and failures may leave records. Do not run on production data. Default fine rate must be 10 for the calculation assertion.
7. Stop launcher-created services using `powershell -ExecutionPolicy Bypass -File .\stop-local.ps1` in the same session after reviewing the PIDs. Or stop STS processes.

## Ports
Eureka 8761; Gateway 8080; Auth 8081; Book 8082; Borrow 8083; Fine 8084.

## Security
Local-only defaults are retained for easy demonstration. Configure JWT_SECRET, GATEWAY_SECRET, ADMIN_PASSWORD and DB_PASSWORD consistently before any deployment, restrict access to internal services, use TLS and do not expose Eureka publicly. Do not disable authentication to make tests pass.

See REVIEW-CHECKLIST.md for marks evidence and remaining limitations. See the original per-module README files for business logic.
