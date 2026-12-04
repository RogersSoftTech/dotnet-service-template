using RogersSoftTech.TemplateService.Application;
using RogersSoftTech.TemplateService.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddApplication();
builder.Services.AddInfrastructure();

var app = builder.Build();

app.MapControllers();
app.Run();

public partial class Program;
