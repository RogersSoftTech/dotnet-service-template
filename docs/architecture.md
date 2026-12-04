# Architecture

The solution is one independently deployable microservice, not four separate services.
API is the composition root and delegates to feature-oriented application code.
Application owns use cases and abstractions. Domain holds business rules without
external frameworks. Infrastructure will implement application abstractions as
real integrations are introduced.

```mermaid
flowchart LR
    API --> Application
    API --> Infrastructure
    Application --> Domain
    Infrastructure --> Application
    Infrastructure --> Domain
```

| Project | Direct project references |
| --- | --- |
| Api | Application, Infrastructure |
| Application | Domain |
| Domain | None |
| Infrastructure | Application, Domain |
| UnitTests | Application, Domain |
| IntegrationTests | Api, Infrastructure |

An architecture test checks this exact reference matrix. The status feature is a
small, removable example; it is not a readiness probe. The domain and
infrastructure start empty of business rules and external implementations.
Add abstractions only for actual use cases, and keep I/O asynchronous with
cancellation propagation. Database, messaging, caching, resilience, authentication,
authorization, and production observability must be designed for each service.
