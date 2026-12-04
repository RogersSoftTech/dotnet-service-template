using Microsoft.Extensions.DependencyInjection;
using RogersSoftTech.TemplateService.Application.Features.Status;

namespace RogersSoftTech.TemplateService.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddSingleton<GetStatusHandler>();
        return services;
    }
}
