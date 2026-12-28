[CmdletBinding()]
param(
    [string]$Root = $env:USERPROFILE,
    [string]$Output = (Join-Path $env:USERPROFILE "WEB4-Audit"),
    [long]$MaxHashBytes = 52428800
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Root)) {
    throw "Root must be provided (or USERPROFILE must be set)."
}
if ([string]::IsNullOrWhiteSpace($Output)) {
    throw "Output must be provided."
}

$rootPath = [System.IO.Path]::GetFullPath($Root)
$outputPath = [System.IO.Path]::GetFullPath($Output)

if (-not [System.IO.Directory]::Exists($rootPath)) {
    throw "Root directory does not exist: $rootPath"
}

# Normalize paths for safe, case-insensitive comparisons on Windows.
$rootPrefix = $rootPath.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
$outputPrefix = $outputPath.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar

New-Item -ItemType Directory -Force -Path $outputPath | Out-Null

$inventory = [System.Collections.Generic.List[object]]::new()
$findings = [System.Collections.Generic.List[object]]::new()
$errors = [System.Collections.Generic.List[object]]::new()
$hashIndex = @{}

$manifestPatterns = @(
    "package.json", "deno.json", "deno.jsonc", "Cargo.toml", "cargo.toml",
    "pyproject.toml", "requirements*.txt", "Pipfile", "go.mod", "go.sum",
    "composer.json", "*.csproj", "*.sln", "Gemfile", "pubspec.yaml",
    "pom.xml", "build.gradle", "build.gradle.kts", "mix.exs", "Makefile"
)

$sensitiveNamePatterns = @(
    ".env", ".env.*", "*.pem", "*.key", "*.p12", "*.pfx",
    "id_rsa", "id_ed25519", "credentials.json", "secrets.json",
    "*secret*", "*credential*", "*.tfstate", "*.tfstate.*",
    "*.kdbx", "*.keystore"
)

$skipDirectoryNames = @(
    "AppData", "Windows", "Program Files", "Program Files (x86)",
    "node_modules", ".git", ".venv", "venv", "__pycache__",
    ".next", ".nuxt", "dist", "build", "target", ".cache"
)

function Test-IsWithinPath {
    param([string]$Candidate, [string]$Parent, [string]$ParentPrefix)
    return (
        $Candidate.Equals($Parent, [System.StringComparison]::OrdinalIgnoreCase) -or
        $Candidate.StartsWith($ParentPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    )
}

function Test-IsSensitiveName {
    param([string]$Name)
    foreach ($pattern in $sensitiveNamePatterns) {
        if ($Name -like $pattern) { return $true }
    }
    return $false
}

Write-Host "Starting read-only Web4 workspace audit..."
Write-Host "Root:   $rootPath"
Write-Host "Output: $outputPath"

# Explicit stack traversal lets the scanner prune excluded directories before
# descending into them. Reparse points are skipped to avoid junction/symlink loops.
$pending = [System.Collections.Generic.Stack[string]]::new()
$pending.Push($rootPath)

while ($pending.Count -gt 0) {
    $current = $pending.Pop()

    try {
        $children = [System.IO.Directory]::GetFileSystemEntries($current)
    }
    catch {
        $errors.Add([pscustomobject]@{
            Path = $current
            Operation = "EnumerateDirectory"
            Message = $_.Exception.Message
        })
        continue
    }

    foreach ($entry in $children) {
        try {
            $attributes = [System.IO.File]::GetAttributes($entry)
            $itemName = [System.IO.Path]::GetFileName($entry)
            $isDirectory = (($attributes -band [System.IO.FileAttributes]::Directory) -ne 0)
            $isReparsePoint = (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)

            if (Test-IsWithinPath -Candidate $entry -Parent $outputPath -ParentPrefix $outputPrefix) {
                continue
            }
            if ($isReparsePoint) {
                $findings.Add([pscustomobject]@{
                    Type = "Skipped reparse point"
                    Path = $entry
                    Severity = "Information"
                })
                continue
            }

            if ($isDirectory) {
                $directory = [System.IO.DirectoryInfo]::new($entry)

                $inventory.Add([pscustomobject]@{
                    Type = "Directory"
                    Name = $directory.Name
                    Path = $directory.FullName
                    Modified = $directory.LastWriteTime
                })

                if ($directory.Name -match '^(HKEY_|cd docs;|deno run)') {
                    $findings.Add([pscustomobject]@{
                        Type = "Unusual directory name"
                        Path = $directory.FullName
                        Severity = "Review"
                    })
                }

                if ([System.IO.Directory]::Exists((Join-Path $entry ".git"))) {
                    $inventory.Add([pscustomobject]@{
                        Type = "Git repository"
                        Name = $directory.Name
                        Path = $directory.FullName
                        Modified = $directory.LastWriteTime
                    })
                }

                if ($itemName -notin $skipDirectoryNames) {
                    $pending.Push($entry)
                }
                continue
            }

            $file = [System.IO.FileInfo]::new($entry)
            $inventory.Add([pscustomobject]@{
                Type = "File"
                Name = $file.Name
                Path = $file.FullName
                SizeBytes = $file.Length
                Extension = $file.Extension
                Modified = $file.LastWriteTime
            })

            if (Test-IsSensitiveName -Name $file.Name) {
                $findings.Add([pscustomobject]@{
                    Type = "Potential sensitive file"
                    Path = $file.FullName
                    Severity = "Review privately; contents were not read or hashed"
                })
                continue
            }

            $isManifest = $false
            foreach ($pattern in $manifestPatterns) {
                if ($file.Name -like $pattern) {
                    $isManifest = $true
                    break
                }
            }
            if ($isManifest) {
                $findings.Add([pscustomobject]@{
                    Type = "Project manifest"
                    Path = $file.FullName
                    Severity = "Information"
                })
            }

            # Hash ordinary files only. Secret-like names and extensions above
            # are deliberately excluded; file contents are never written to reports.
            if ($file.Length -le $MaxHashBytes) {
                try {
                    $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256 -ErrorAction Stop).Hash
                    if (-not $hashIndex.ContainsKey($hash)) {
                        $hashIndex[$hash] = [System.Collections.Generic.List[string]]::new()
                    }
                    $hashIndex[$hash].Add($file.FullName)
                }
                catch {
                    $errors.Add([pscustomobject]@{
                        Path = $file.FullName
                        Operation = "HashFile"
                        Message = $_.Exception.Message
                    })
                }
            }
        }
        catch {
            $errors.Add([pscustomobject]@{
                Path = $entry
                Operation = "InspectEntry"
                Message = $_.Exception.Message
            })
        }
    }
}

$duplicates = foreach ($entry in $hashIndex.GetEnumerator()) {
    if ($entry.Value.Count -gt 1) {
        [pscustomobject]@{
            SHA256 = $entry.Key
            Count = $entry.Value.Count
            Paths = @($entry.Value)
        }
    }
}

$inventory | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $outputPath "inventory.json") -Encoding UTF8
$findings | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $outputPath "findings.json") -Encoding UTF8
@($duplicates) | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $outputPath "duplicates.json") -Encoding UTF8
$errors | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $outputPath "errors.json") -Encoding UTF8
$inventory | Export-Csv -LiteralPath (Join-Path $outputPath "inventory.csv") -NoTypeInformation -Encoding UTF8

Write-Host ""
Write-Host "Audit collection complete."
Write-Host "Inventory:  $(Join-Path $outputPath 'inventory.json')"
Write-Host "Findings:   $(Join-Path $outputPath 'findings.json')"
Write-Host "Duplicates: $(Join-Path $outputPath 'duplicates.json')"
Write-Host "Errors:     $(Join-Path $outputPath 'errors.json')"
Write-Host ""
Write-Host "Source files were not intentionally modified or deleted."
