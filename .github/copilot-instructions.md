# Repository instructions

- Keep all production projects within one independently deployed microservice.
- Respect the project-reference matrix in docs/architecture.md. Domain has no external framework dependencies; Application must not depend on Infrastructure or API.
- Organize application use cases by feature. Keep controllers limited to HTTP concerns.
- Use built-in dependency injection, nullable reference types, async I/O and cancellation tokens.
- Add focused tests for behavior and dependency boundaries. Do not require external infrastructure in baseline tests.
- Never log secrets or sensitive data. Validate inputs and configure authentication and authorization for each production service.
- Do not add a database, messaging, caching, mediator framework, or other dependencies without a concrete requirement.
- Preserve the template's name substitution and short architectural directory names.
