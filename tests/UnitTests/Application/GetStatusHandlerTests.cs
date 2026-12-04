using RogersSoftTech.TemplateService.Application.Features.Status;

namespace RogersSoftTech.TemplateService.UnitTests.Application;

public sealed class GetStatusHandlerTests
{
    [Fact]
    public void Handle_ReturnsRunningStatus()
    {
        var result = new GetStatusHandler().Handle();

        Assert.Equal("Running", result.Status);
    }
}
