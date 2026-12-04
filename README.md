# .NET Service Template

An installable `dotnet new` template for creating a minimal ASP.NET Core service.

## Requirements

- .NET 10 SDK

## Install and create a service

From this repository's directory, install the template:

```bash
dotnet new install .
```

Create a service named `MyService`:

```bash
dotnet new service --name MyService
cd MyService
```

## Build and run

```bash
dotnet build
dotnet run --urls http://localhost:5000
```

The service provides a root endpoint at `/` and a health check at `/health`.
For example, verify the health check with:

```bash
curl http://localhost:5000/health
```
