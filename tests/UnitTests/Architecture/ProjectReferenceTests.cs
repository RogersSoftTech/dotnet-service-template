using System.Xml.Linq;

namespace RogersSoftTech.TemplateService.UnitTests.Architecture;

public sealed class ProjectReferenceTests
{
    [Fact]
    public void Projects_OnlyReferenceTheirAllowedDependencies()
    {
        var root = FindSolutionRoot();
        var expected = new Dictionary<string, string[]>
        {
            ["src/Api"] = ["Application", "Infrastructure"],
            ["src/Application"] = ["Domain"],
            ["src/Domain"] = [],
            ["src/Infrastructure"] = ["Application", "Domain"],
            ["tests/UnitTests"] = ["Application", "Domain"],
            ["tests/IntegrationTests"] = ["Api", "Infrastructure"]
        };

        foreach (var (directory, allowed) in expected)
        {
            var project = Assert.Single(Directory.GetFiles(Path.Combine(root, directory), "*.csproj"));
            var actual = XDocument.Load(project)
                .Descendants("ProjectReference")
                .Select(reference => Path.GetFileName(Path.GetDirectoryName(
                    Path.GetFullPath(reference.Attribute("Include")!.Value, Path.GetDirectoryName(project)!))!))
                .Order(StringComparer.Ordinal)
                .ToArray();

            Assert.Equal(allowed.Order(StringComparer.Ordinal), actual);
        }
    }

    private static string FindSolutionRoot()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null && Directory.GetFiles(directory.FullName, "*.slnx").Length == 0)
        {
            directory = directory.Parent;
        }

        return directory?.FullName ?? throw new InvalidOperationException("Solution root not found.");
    }
}
