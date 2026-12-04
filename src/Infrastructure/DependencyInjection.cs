using Microsoft.Extensions.DependencyInjection;

namespace RogersSoftTech.TemplateService.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services)
    {
        // Register external implementations here when the service needs them.
        return services;
    }
}
