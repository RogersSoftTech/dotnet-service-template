FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source
COPY Directory.Build.props Directory.Packages.props global.json ./
COPY src/Api/RogersSoftTech.TemplateService.Api.csproj src/Api/
COPY src/Application/RogersSoftTech.TemplateService.Application.csproj src/Application/
COPY src/Domain/RogersSoftTech.TemplateService.Domain.csproj src/Domain/
COPY src/Infrastructure/RogersSoftTech.TemplateService.Infrastructure.csproj src/Infrastructure/
RUN dotnet restore src/Api/RogersSoftTech.TemplateService.Api.csproj
COPY src/ src/
RUN dotnet publish src/Api/RogersSoftTech.TemplateService.Api.csproj -c Release --no-restore -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "RogersSoftTech.TemplateService.Api.dll"]
