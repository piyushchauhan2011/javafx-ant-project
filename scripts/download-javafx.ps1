$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir

$JavaFxVersion = if ($env:JAVA_FX_VERSION) { $env:JAVA_FX_VERSION } else { '21.0.10' }
$SdkDirName = 'javafx-sdk-21'
$InstallDir = Join-Path $RepoRoot "lib/$SdkDirName"
$LibDir = Join-Path $InstallDir 'lib'
$TempDir = Join-Path $RepoRoot 'lib/.javafx-download'

function Get-Classifier {
    if ($IsMacOS) {
        if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq [System.Runtime.InteropServices.Architecture]::Arm64) {
            return 'osx-aarch64'
        }

        return 'osx-x64'
    }

    if ($IsLinux) {
        if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq [System.Runtime.InteropServices.Architecture]::Arm64) {
            return 'linux-aarch64'
        }

        return 'linux-x64'
    }

    if ($IsWindows) {
        return 'windows-x64'
    }

    throw 'Unsupported operating system.'
}

if (Test-Path (Join-Path $LibDir 'javafx.base.jar')) {
    Write-Host "JavaFX SDK already present at $InstallDir"
    exit 0
}

$classifier = Get-Classifier
$archiveName = 'openjfx-{0}_{1}_bin-sdk.zip' -f $JavaFxVersion, $classifier
$downloadUrl = "https://download2.gluonhq.com/openjfx/$JavaFxVersion/$archiveName"
$archivePath = Join-Path $TempDir $archiveName
$extractedDir = Join-Path $TempDir "javafx-sdk-$JavaFxVersion"

if (Test-Path $TempDir) {
    Remove-Item $TempDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $TempDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $RepoRoot 'lib') | Out-Null

Write-Host "Downloading JavaFX SDK $JavaFxVersion for $classifier"
Write-Host "URL: $downloadUrl"
Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath

Write-Host 'Extracting archive'
Expand-Archive -Path $archivePath -DestinationPath $TempDir -Force

if (-not (Test-Path $extractedDir)) {
    throw "Expected extracted directory not found: $extractedDir"
}

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
}

Move-Item -Path $extractedDir -Destination $InstallDir
Remove-Item $TempDir -Recurse -Force

Write-Host "JavaFX SDK installed at $InstallDir"
Write-Host 'Next: ant run -Dmain.class=com.example.Main'
