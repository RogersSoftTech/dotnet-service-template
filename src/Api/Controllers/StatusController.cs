using Microsoft.AspNetCore.Mvc;
using RogersSoftTech.TemplateService.Application.Features.Status;

namespace RogersSoftTech.TemplateService.Api.Controllers;

[ApiController]
[Route("api/status")]
public sealed class StatusController(GetStatusHandler handler) : ControllerBase
{
    [HttpGet]
    public ActionResult<StatusResponse> Get() => Ok(handler.Handle());
}
