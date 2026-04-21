# JavaFX Ant Project

This repository contains small JavaFX examples built with Ant. The project expects a local JavaFX SDK under `lib/javafx-sdk-21/lib`, but that SDK is intentionally not committed.

## First-time setup

Prerequisites:

- JDK 21 or newer on your `PATH`
- Apache Ant on your `PATH`
- Internet access to download the JavaFX SDK

From the repository root, download the SDK:

### macOS or Linux

```bash
chmod +x scripts/download-javafx.sh
./scripts/download-javafx.sh
```

### Windows PowerShell

```powershell
pwsh -File scripts/download-javafx.ps1
```

The scripts download JavaFX SDK 21.0.10 from Gluon and place it in `lib/javafx-sdk-21`, which matches the Ant build.

If you need a different patch release, set `JAVA_FX_VERSION` before running the script.

Examples:

```bash
JAVA_FX_VERSION=21.0.10 ./scripts/download-javafx.sh
```

```powershell
$env:JAVA_FX_VERSION = '21.0.10'
pwsh -File scripts/download-javafx.ps1
```

## Run examples

Run the default example:

```bash
ant run
```

Run a specific example class:

```bash
ant run -Dmain.class=com.example.ShapesAndMesh
ant run -Dmain.class=com.example.SimpleSphere
ant run -Dmain.class=com.example.Snowman
ant run -Dmain.class=com.example.FontDemo
```

List a few known entry points:

```bash
ant examples
```

Show setup guidance from Ant:

```bash
ant setup-help
```

## What happens if JavaFX is missing

`ant compile` and `ant run` now fail early with a clear onboarding message if `lib/javafx-sdk-21/lib/javafx.base.jar` is not present.

## Troubleshooting

- If the download script says `curl`, `unzip`, or `pwsh` is missing, install that tool and rerun the script.
- If Ant cannot find `javac`, make sure your JDK is installed and `JAVA_HOME` or `PATH` points to it.
- If you already have the SDK installed, rerunning the script is safe; it exits immediately when the expected jar already exists.
