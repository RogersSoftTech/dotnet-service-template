# RogersSoftTech .NET Microservice Template

A .NET 10 controller-based API template using Clean Architecture, feature-based
application code, built-in dependency injection, central package management,
xUnit and a multi-stage container. The included `GET /api/status` is removable
demonstration code, not a production health check.

## Architecture

The short `src/Api`, `src/Application`, `src/Domain`, and `src/Infrastructure`
directories contain projects named `RogersSoftTech.TemplateService.<Layer>`.
Tests live under `tests/UnitTests` and `tests/IntegrationTests`. See
[architecture](docs/architecture.md) for responsibilities and allowed references.
All projects together form one service; no database or other external system is
required.

## Prerequisites and development

Install the .NET 10 SDK. `global.json` selects the latest installed .NET 10
feature band starting at 10.0.100. Docker is optional for container builds.

```sh
dotnet restore
dotnet build -c Release --no-restore
dotnet test -c Release --no-build --no-restore
dotnet run --project src/Api
```

In the template source, run `./tests/TemplateSmokeTests.ps1` with PowerShell
to verify both generation paths and build and test a generated service. In an
already generated service, the template-only smoke tests report a skip.

Open `/api/status` on the address printed by the application. Configure
ASP.NET Core via environment variables or configuration files; do not commit
secrets. This baseline does not provide production authentication,
authorization, HTTPS termination, health checks, or telemetry. Configure those
for the service and its hosting environment before production.

```sh
docker build -t notification-service .
docker run --rm -p 8080:8080 notification-service
```

## Create a service from a GitHub template

Create a repository from this GitHub template. The **Initialize service**
workflow uses the repository name, verifies the generated solution, and commits
the renamed files to the default branch. It runs on default-branch creation or
push, with an hourly scheduled fallback if GitHub does not deliver an initial
event. Check the Actions tab and wait for it to finish before cloning or
starting work. The workflow skips this template repository and initialized
services. It runs automatically only while the generated repository has a
single commit; if that is no longer true, run it manually from the Actions tab.

Actions must be enabled and permitted to write repository contents. Organization
policies or branch protection may block the commit; in that case, adjust the
permissions or initialize a clone manually and submit the changes using your
usual branch and review process. Scheduled workflows can be delayed or disabled
by GitHub. GitHub does not trigger a separate push CI run for a commit made with
`GITHUB_TOKEN`, so the initialization workflow runs the solution tests itself.

For manual initialization, clone the fresh repository and run the initializer
with PowerShell 7 or Windows PowerShell 5.1:

```powershell
./initialize.ps1
# Or explicitly override the repository directory name:
./initialize.ps1 -ApplicationName notification-service
```

The script defaults to the repository directory name, converts `notification-service`
to `NotificationService`, and updates the solution, project files, namespaces,
references, and container entry point without renaming architectural directories
or changing Git history or configuration. Run it once on a fresh template copy.
It refuses to overwrite existing destination project or solution files. Review
the changes and run the build and tests.

## Create a service with dotnet new

Install the template from a local clone, then generate into a new directory:

```sh
dotnet new install <path-to-template-repository>
dotnet new rogers-microservice -o notification-service
# An explicit name takes precedence over the output directory:
dotnet new rogers-microservice -o another-directory --ApplicationName notification-service
```

Use names starting with an ASCII letter and containing letters, digits, hyphens,
or underscores; separators must appear between nonempty segments. Prefer
lowercase kebab-case or an existing PascalCase identifier. Project names,
namespaces, solution references, and the Docker entry point are generated
accordingly. `-n` also supplies the name if `--ApplicationName` is omitted.
Uninstall the local template with `dotnet new uninstall <path-to-template-repository>`.

The generated project is a normal solution. The template configuration is not
copied into the output; the initializer is intended for fresh GitHub template
copies, not for running again on already generated services.
