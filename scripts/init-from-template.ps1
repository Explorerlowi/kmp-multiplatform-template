#!/usr/bin/env pwsh
# Initialize a new project from this KMP template.
# Renames package, project name, app display names, and source directories.
#
# Example:
#   .\scripts\init-from-template.ps1 -PackageName com.acme.todo -ProjectName TodoApp -AppName Todo -AppNameZh Todo -InitGit

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$')]
    [string]$PackageName,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z][A-Za-z0-9 _.-]*$')]
    [string]$ProjectName,

    [string]$AppName,

    [string]$AppNameZh,

    [string]$OutputDir,

    [string]$TemplateDir,

    [string]$Homepage = "",

    [switch]$InPlace,

    [switch]$RemoveLoginSample,

    [switch]$InitGit
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not $AppName) { $AppName = $ProjectName }
if (-not $AppNameZh) { $AppNameZh = $AppName }

$OldPackage = "com.example.myapp"
$OldPackagePath = "com/example/myapp"
$OldRootName = "KMPMultiplatformTemplate"
$OldDesktopTitle = "KMP Multiplatform Template"
$OldAppNameEn = "KMP Template"
# "KMP 模板" via codepoints to avoid encoding issues on Windows PowerShell 5.x
$OldAppNameZh = "KMP " + [char]0x6A21 + [char]0x677F
$OldSharedSummary = "KMP Multiplatform Template shared module"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $TemplateDir) {
    $TemplateDir = (Resolve-Path (Join-Path $ScriptDir "..")).Path
} else {
    $TemplateDir = (Resolve-Path $TemplateDir).Path
}

if (-not $OutputDir) {
    $OutputDir = Join-Path (Split-Path -Parent $TemplateDir) $ProjectName
}

$NewPackagePath = $PackageName.Replace(".", "/")

function Write-Step([string]$Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Assert-PackageNotTemplate {
    if ($PackageName -eq $OldPackage) {
        throw "PackageName must not remain the template package: $OldPackage"
    }
}

function Copy-Template {
    param([string]$Source, [string]$Destination)

    if (Test-Path $Destination) {
        throw "Output directory already exists: $Destination"
    }

    Write-Step "Copy template to $Destination"
    # Template-only scaffolding: keep AGENTS.md, skip README/CHECKLIST/scripts
    $excludeDirs = @(
        ".git", ".gradle", ".idea", ".kotlin", "build", "Pods", "DerivedData", "scripts"
    )
    $excludeFiles = @(
        "local.properties",
        "keystore.properties",
        "README.md",
        "CHECKLIST-BEFORE-NEW-PROJECT.md"
    )
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null

    Get-ChildItem -Path $Source -Force | ForEach-Object {
        $name = $_.Name
        if ($excludeDirs -contains $name) { return }
        if ($excludeFiles -contains $name) { return }

        $dest = Join-Path $Destination $name
        if ($_.PSIsContainer) {
            Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
            Get-ChildItem -Path $dest -Directory -Recurse -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -in @("build", ".gradle", ".kotlin", "Pods") } |
                ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
        } else {
            Copy-Item -Path $_.FullName -Destination $dest -Force
        }
    }
}

function Get-TextFiles([string]$Root) {
    $extensions = @(
        "*.kt", "*.kts", "*.xml", "*.swift", "*.properties", "*.toml",
        "*.md", "*.mdc", "*.pbxproj", "*.podspec", "*.plist", "*.strings",
        "*.gradle", "Podfile", "*.txt", "*.bat", "*.ps1"
    )
    $files = @()
    foreach ($ext in $extensions) {
        $files += Get-ChildItem -Path $Root -Filter $ext -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object {
                $_.FullName -notmatch '[\\/](build|\.gradle|\.idea|\.kotlin|Pods|DerivedData|scripts)[\\/]'
            }
    }
    return $files | Sort-Object FullName -Unique
}

function Replace-InFiles([string]$Root) {
    Write-Step "Replace package and app name text"
    $replacements = [ordered]@{
        $OldPackage       = $PackageName
        $OldPackagePath   = $NewPackagePath
        $OldRootName      = $ProjectName
        $OldDesktopTitle  = $AppName
        $OldAppNameEn     = $AppName
        $OldAppNameZh     = $AppNameZh
        $OldSharedSummary = "$AppName shared module"
        "com.example.myapp.iosApp" = "$PackageName.iosApp"
        "com.example.myapp.android" = "$PackageName.android"
        "com.example.myapp.shared" = "$PackageName.shared"
        "com.example.myapp.core.design" = "$PackageName.core.design"
        "com.example.myapp.core.test" = "$PackageName.core.test"
        "com.example.myapp.desktop.MainKt" = "$PackageName.desktop.MainKt"
    }

    if ($Homepage) {
        $replacements["https://github.com/Explorerlowi/kmp-multiplatform-template"] = $Homepage
    }

    $files = Get-TextFiles -Root $Root
    foreach ($file in $files) {
        $content = [System.IO.File]::ReadAllText($file.FullName)
        $original = $content
        foreach ($key in $replacements.Keys) {
            $content = $content.Replace($key, [string]$replacements[$key])
        }
        if ($content -ne $original) {
            $utf8NoBom = New-Object System.Text.UTF8Encoding $false
            [System.IO.File]::WriteAllText($file.FullName, $content, $utf8NoBom)
            $rel = $file.FullName.Substring($Root.Length).TrimStart("\", "/")
            Write-Host "  updated: $rel"
        }
    }
}

function Move-PackageDirectories([string]$Root) {
    Write-Step "Rename source dirs $OldPackagePath -> $NewPackagePath"

    $markers = @(Get-ChildItem -Path $Root -Directory -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $_.FullName -match '[\\/]com[\\/]example[\\/]myapp$' -and
            $_.FullName -notmatch '[\\/](build|\.gradle|\.idea|\.kotlin)[\\/]'
        })

    foreach ($oldDir in $markers) {
        $sourceRoot = Split-Path (Split-Path (Split-Path $oldDir.FullName -Parent) -Parent) -Parent
        $newDir = Join-Path $sourceRoot ($NewPackagePath -replace "/", [IO.Path]::DirectorySeparatorChar)

        if ($oldDir.FullName -eq $newDir) { continue }
        if (-not (Test-Path $oldDir.FullName)) { continue }

        $relOld = $oldDir.FullName.Substring($Root.Length).TrimStart("\", "/")
        $relNew = $newDir.Substring($Root.Length).TrimStart("\", "/")
        Write-Host "  $relOld"
        Write-Host "    -> $relNew"

        New-Item -ItemType Directory -Path $newDir -Force | Out-Null
        Get-ChildItem -Path $oldDir.FullName -Force | ForEach-Object {
            Move-Item -Path $_.FullName -Destination (Join-Path $newDir $_.Name) -Force
        }

        $toRemove = $oldDir.FullName
        while ($toRemove -and (Test-Path $toRemove) -and ($toRemove.Length -gt $sourceRoot.Length)) {
            $items = @(Get-ChildItem -Path $toRemove -Force -ErrorAction SilentlyContinue)
            if ($items.Count -gt 0) { break }
            $parent = Split-Path $toRemove -Parent
            Remove-Item $toRemove -Force -ErrorAction SilentlyContinue
            $toRemove = $parent
        }
    }
}

function Remove-LoginSampleDirs([string]$Root) {
    Write-Step "Remove Login sample directories"
    $paths = @(
        "shared/src/commonMain/kotlin/$NewPackagePath/feature/login",
        "shared/src/commonTest/kotlin/$NewPackagePath/feature/login",
        "androidApp/src/main/java/$NewPackagePath/android/feature/login",
        "desktopApp/src/desktopMain/kotlin/$NewPackagePath/desktop/feature/login",
        "iosApp/iosApp/feature/login"
    )
    foreach ($rel in $paths) {
        $full = Join-Path $Root ($rel -replace "/", [IO.Path]::DirectorySeparatorChar)
        if (Test-Path $full) {
            Remove-Item $full -Recurse -Force
            Write-Host "  removed: $rel"
        }
    }
    Write-Host "  NOTE: Manually clean Login refs in Koin, MainActivity, Desktop Main, iOS ContentView." -ForegroundColor Yellow
}

function Update-IosInfoPlist([string]$Root) {
    $plist = Join-Path $Root "iosApp/iosApp/Info.plist"
    if (-not (Test-Path $plist)) { return }
    Write-Step "Update iOS Info.plist display name"
    $content = [System.IO.File]::ReadAllText($plist)
    $content = $content -replace "(?s)(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)", "`${1}$AppName`${2}"
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($plist, $content, $utf8NoBom)
}

function Show-Summary([string]$Root) {
    Write-Host ""
    Write-Host "Init done." -ForegroundColor Green
    Write-Host "  Output:     $Root"
    Write-Host "  Package:    $PackageName"
    Write-Host "  Project:    $ProjectName"
    Write-Host "  AppName EN: $AppName"
    Write-Host "  AppName ZH: $AppNameZh"
    Write-Host ""
    Write-Host "Next steps:"
    Write-Host "  1. Copy local.properties or set sdk.dir"
    Write-Host "  2. cd `"$Root`""
    Write-Host "  3. .\gradlew :androidApp:assembleDebug"
    Write-Host "  4. .\gradlew :desktopApp:run"
    Write-Host "  5. See template CHECKLIST-BEFORE-NEW-PROJECT.md for icons, env, Login sample"
    Write-Host ""
}

Assert-PackageNotTemplate

Write-Host "Template: $TemplateDir"
Write-Host "Package:  $PackageName"
Write-Host "Project:  $ProjectName"

if ($InPlace) {
    $target = $TemplateDir
    Write-Host "Mode: InPlace (modifies template directory)" -ForegroundColor Yellow
} else {
    Copy-Template -Source $TemplateDir -Destination $OutputDir
    $target = $OutputDir
}

Replace-InFiles -Root $target
Move-PackageDirectories -Root $target
Update-IosInfoPlist -Root $target

if ($RemoveLoginSample) {
    Remove-LoginSampleDirs -Root $target
}

if ($InitGit) {
    Write-Step "git init"
    Push-Location $target
    try {
        if (-not (Test-Path ".git")) {
            git init | Out-Null
            Write-Host "  git repository initialized"
        }
    } finally {
        Pop-Location
    }
}

Show-Summary -Root $target
