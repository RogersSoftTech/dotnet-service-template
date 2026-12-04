namespace RogersSoftTech.TemplateService.Application.Features.Status;

public sealed class GetStatusHandler
{
    public StatusResponse Handle() => new("Running");
}
