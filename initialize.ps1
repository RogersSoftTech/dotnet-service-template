[CmdletBinding()]
param(
    [string] $ApplicationName = (Split-Path -Leaf $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$sourceName = 'Template' + 'Service'

if ($ApplicationName -cnotmatch '^[A-Za-z][A-Za-z0-9]*(?:[-_][A-Za-z0-9]+)*$') {
    throw 'ApplicationName must start with a letter and contain only letters, digits, hyphens, or underscores between name segments.'
}

$name = ($ApplicationName -split '[-_]' | ForEach-Object {
    $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1)
}) -join ''

$solution = Join-Path $PSScriptRoot "RogersSoftTech.$sourceName.slnx"
$projectFiles = @(
    "src/Api/RogersSoftTech.$sourceName.Api.csproj",
    "src/Application/RogersSoftTech.$sourceName.Application.csproj",
    "src/Domain/RogersSoftTech.$sourceName.Domain.csproj",
    "src/Infrastructure/RogersSoftTech.$sourceName.Infrastructure.csproj",
    "tests/UnitTests/RogersSoftTech.$sourceName.UnitTests.csproj",
    "tests/IntegrationTests/RogersSoftTech.$sourceName.IntegrationTests.csproj"
)
$contentFiles = @(
    'src/Api/Program.cs',
    'src/Api/Controllers/StatusController.cs',
    'src/Application/DependencyInjection.cs',
    'src/Application/Features/Status/GetStatusHandler.cs',
    'src/Application/Features/Status/StatusResponse.cs',
    'src/Infrastructure/DependencyInjection.cs',
    'tests/UnitTests/Application/GetStatusHandlerTests.cs',
    'tests/UnitTests/Architecture/ProjectReferenceTests.cs',
    'tests/IntegrationTests/Api/StatusEndpointTests.cs',
    'Dockerfile',
    'README.md',
    'docs/architecture.md'
)

if (-not (Test-Path -LiteralPath $solution -PathType Leaf)) {
    throw 'The original template solution was not found. Initialize only a fresh copy of the template.'
}
if ($name -ceq $sourceName) {
    throw 'Choose an application name different from the template placeholder.'
}

$files = @($solution) + @($projectFiles + $contentFiles | ForEach-Object { Join-Path $PSScriptRoot $_ })
foreach ($file in $files) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Expected template file not found: $file"
    }
}

$renameFiles = @($solution) + @($projectFiles | ForEach-Object { Join-Path $PSScriptRoot $_ })
foreach ($file in $renameFiles) {
    $target = Join-Path (Split-Path -Parent $file) ((Split-Path -Leaf $file).Replace($sourceName, $name))
    if (Test-Path -LiteralPath $target) {
        throw "Cannot rename $file because the target already exists: $target"
    }
}

$utf8 = [System.Text.UTF8Encoding]::new($false)
foreach ($file in $files) {
    $content = [System.IO.File]::ReadAllText($file)
    if ($content.Contains($sourceName)) {
        [System.IO.File]::WriteAllText($file, $content.Replace($sourceName, $name), $utf8)
    }
}
foreach ($file in $renameFiles) {
    Rename-Item -LiteralPath $file -NewName ((Split-Path -Leaf $file).Replace($sourceName, $name))
}

Write-Host "Initialized RogersSoftTech.$name. Git configuration and history were not changed."
