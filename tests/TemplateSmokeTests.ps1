$ErrorActionPreference = 'Stop'
$sourceRoot = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("microservice-template-" + [guid]::NewGuid())
$oldCliHome = $env:DOTNET_CLI_HOME
$oldTelemetry = $env:DOTNET_CLI_TELEMETRY_OPTOUT
$oldPackages = $env:NUGET_PACKAGES
$oldGenerateCertificate = $env:DOTNET_GENERATE_ASPNET_CERTIFICATE
$placeholder = 'Template' + 'Service'

if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot "RogersSoftTech.$placeholder.slnx"))) {
    $solutions = @(Get-ChildItem -LiteralPath $sourceRoot -Filter '*.slnx' -File)
    if ($solutions.Count -ne 1) {
        throw 'Expected exactly one generated service solution.'
    }
    Write-Host 'Template smoke tests are only applicable to the template source.'
    return
}

function Assert-FileExists([string] $Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "Expected file not found: $Path"
    }
}

function Invoke-Dotnet {
    & dotnet @args
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet failed with exit code $LASTEXITCODE."
    }
}

try {
    New-Item -ItemType Directory -Path $testRoot | Out-Null
    $packageLocation = & dotnet nuget locals global-packages --list
    if ($LASTEXITCODE -ne 0 -or $packageLocation -notmatch '^global-packages:\s*(.+)$') {
        throw 'Unable to determine the NuGet global packages directory.'
    }
    $env:NUGET_PACKAGES = $Matches[1]
    $env:DOTNET_CLI_HOME = Join-Path $testRoot 'cli-home'
    $env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
    $env:DOTNET_GENERATE_ASPNET_CERTIFICATE = 'false'
    $defaultOutput = Join-Path $testRoot 'notification-service'
    $explicitOutput = Join-Path $testRoot 'explicit'
    $pascalOutput = Join-Path $testRoot 'pascal'

    Invoke-Dotnet new install $sourceRoot
    Invoke-Dotnet new rogers-microservice -o $defaultOutput
    Invoke-Dotnet new rogers-microservice -o $explicitOutput --ApplicationName billing-service
    Invoke-Dotnet new rogers-microservice -o $pascalOutput -n NotificationService

    foreach ($case in @(
        @{ Path = $defaultOutput; Name = 'NotificationService' },
        @{ Path = $explicitOutput; Name = 'BillingService' },
        @{ Path = $pascalOutput; Name = 'NotificationService' }
    )) {
        Assert-FileExists (Join-Path $case.Path "RogersSoftTech.$($case.Name).slnx")
        Assert-FileExists (Join-Path $case.Path "src/Api/RogersSoftTech.$($case.Name).Api.csproj")
        Assert-FileExists (Join-Path $case.Path '.github/workflows/ci.yml')
        Assert-FileExists (Join-Path $case.Path '.github/workflows/initialize.yml')
        $controller = [System.IO.File]::ReadAllText((Join-Path $case.Path 'src/Api/Controllers/StatusController.cs'))
        $dockerfile = [System.IO.File]::ReadAllText((Join-Path $case.Path 'Dockerfile'))
        if (-not $controller.Contains("RogersSoftTech.$($case.Name).Api.Controllers") -or
            -not $dockerfile.Contains("RogersSoftTech.$($case.Name).Api.dll")) {
            throw "Generated namespace or container entry point is incorrect for $($case.Name)."
        }
        foreach ($excluded in @('.git', '.vscode', '.template.config')) {
            if (Test-Path -LiteralPath (Join-Path $case.Path $excluded)) {
                throw "Unexpected generated path: $excluded"
            }
        }
    }

    $githubCopy = Join-Path $testRoot 'order-service'
    New-Item -ItemType Directory -Path $githubCopy | Out-Null
    $files = foreach ($directory in @('src', 'tests', 'docs', '.github', '.template.config')) {
        Get-ChildItem -LiteralPath (Join-Path $sourceRoot $directory) -File -Recurse -Force |
            Where-Object { $_.FullName -notmatch '[/\\](bin|obj|TestResults)[/\\]' }
    }
    $files += foreach ($file in @('initialize.ps1', 'README.md', 'Dockerfile', '.gitignore',
            '.dockerignore', '.editorconfig', 'global.json', 'Directory.Build.props',
            'Directory.Packages.props', "RogersSoftTech.$placeholder.slnx")) {
        Get-Item -LiteralPath (Join-Path $sourceRoot $file) -Force
    }
    foreach ($file in $files) {
        $relativePath = $file.FullName.Substring($sourceRoot.Length + 1)
        $destination = Join-Path $githubCopy $relativePath
        $parent = Split-Path -Parent $destination
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Copy-Item -LiteralPath $file.FullName -Destination $destination
    }

    $initializer = Join-Path $githubCopy 'initialize.ps1'
    try {
        & $initializer -ApplicationName 'invalid name'
        throw 'Invalid name was accepted.'
    }
    catch {
        if ($_.Exception.Message -notlike 'ApplicationName must*') { throw }
    }

    $conflict = Join-Path $githubCopy 'RogersSoftTech.OrderService.slnx'
    [System.IO.File]::WriteAllText($conflict, 'existing file')
    try {
        & $initializer
        throw 'Conflicting destination was accepted.'
    }
    catch {
        if ($_.Exception.Message -notlike 'Cannot rename*') { throw }
    }
    if ([System.IO.File]::ReadAllText($conflict) -ne 'existing file') {
        throw 'Initializer changed a conflicting file.'
    }
    Remove-Item -LiteralPath $conflict

    & $initializer
    Assert-FileExists (Join-Path $githubCopy 'RogersSoftTech.OrderService.slnx')
    Assert-FileExists (Join-Path $githubCopy 'src/Api/RogersSoftTech.OrderService.Api.csproj')
    & (Join-Path $githubCopy 'tests/TemplateSmokeTests.ps1')
    try {
        & $initializer -ApplicationName 'another-service'
        throw 'Repeated initialization was accepted.'
    }
    catch {
        if ($_.Exception.Message -notlike 'The original template solution was not found*') { throw }
    }

    Push-Location $defaultOutput
    try {
        Invoke-Dotnet test -c Release
    }
    finally {
        Pop-Location
    }
    Write-Host 'Template smoke tests passed.'
}
finally {
    $env:DOTNET_CLI_HOME = $oldCliHome
    $env:DOTNET_CLI_TELEMETRY_OPTOUT = $oldTelemetry
    $env:NUGET_PACKAGES = $oldPackages
    $env:DOTNET_GENERATE_ASPNET_CERTIFICATE = $oldGenerateCertificate
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
