param(
    [string]$Root = "$env:USERPROFILE",
    [string]$Output = "$env:USERPROFILE\WEB4-Audit"
)

$ErrorActionPreference = "Continue"

New-Item -ItemType Directory -Force -Path $Output | Out-Null

$inventory = [System.Collections.Generic.List[object]]::new()
$findings = [System.Collections.Generic.List[object]]::new()
$hashes = @{}

$manifestNames = @(
    "package.json",
    "deno.json",
    "deno.jsonc",
    "Cargo.toml",
    "pyproject.toml",
    "requirements.txt",
    "Pipfile",
    "go.mod",
    "Cargo.lock",
    "composer.json",
    "*.csproj",
    "*.sln",
    "Gemfile",
    "pubspec.yaml"
)

$suspiciousNames = @(
    "env.var",
    ".env",
    "id_rsa",
    "id_ed25519",
    "credentials.json",
    "secrets.json"
)

Write-Host "Starting read-only workspace audit..."
Write-Host "Root: $Root"

$skip = @(
    "\AppData\",
    "\Windows\",
    "\Program Files\",
    "\Program Files (x86)\",
    "\node_modules\",
    "\.git\objects\",
    "\.venv\",
    "\venv\"
)

$dirs = Get-ChildItem -LiteralPath $Root -Directory -Recurse -Force `
    -ErrorAction SilentlyContinue |
    Where-Object {
        $path = $_.FullName
        -not ($skip | Where-Object { $path.Contains($_) })
    }

$allFiles = Get-ChildItem -LiteralPath $Root -File -Recurse -Force `
    -ErrorAction SilentlyContinue |
    Where-Object {
        $path = $_.FullName
        -not ($skip | Where-Object { $path.Contains($_) })
    }

foreach ($dir in $dirs) {
    $path = $dir.FullName

    $inventory.Add([pscustomobject]@{
        Type = "Directory"
        Name = $dir.Name
        Path = $path
        Modified = $dir.LastWriteTime
    })

    if ($dir.Name -match '^(HKEY_|cd docs;|deno run)') {
        $findings.Add([pscustomobject]@{
            Type = "Unusual directory name"
            Path = $path
            Severity = "Review"
        })
    }

    if (Test-Path (Join-Path $path ".git")) {
        $inventory.Add([pscustomobject]@{
            Type = "Git repository"
            Name = $dir.Name
            Path = $path
            Modified = $dir.LastWriteTime
        })
    }
}

foreach ($file in $allFiles) {
    $path = $file.FullName

    $inventory.Add([pscustomobject]@{
        Type = "File"
        Name = $file.Name
        Path = $path
        SizeBytes = $file.Length
        Extension = $file.Extension
        Modified = $file.LastWriteTime
    })

    if ($file.Name -in $suspiciousNames -or
        $file.Name -match '\.env(\..+)?$') {
        $findings.Add([pscustomobject]@{
            Type = "Potential sensitive configuration"
            Path = $path
            Severity = "Review privately"
        })
    }

    if ($file.Name -in $manifestNames -or
        $file.Extension -eq ".csproj") {
        $findings.Add([pscustomobject]@{
            Type = "Project manifest"
            Path = $path
            Severity = "Information"
        })
    }

    # Hash files for exact duplicate detection.
    # Exclude very large files to keep collection practical.
    if ($file.Length -le 50MB) {
        try {
            $hash = (Get-FileHash -LiteralPath $path `
                -Algorithm SHA256 -ErrorAction Stop).Hash

            if (-not $hashes.ContainsKey($hash)) {
                $hashes[$hash] = [System.Collections.Generic.List[string]]::new()
            }

            $hashes[$hash].Add($path)
        }
        catch {
            continue
        }
    }
}

$duplicates = foreach ($entry in $hashes.GetEnumerator()) {
    if ($entry.Value.Count -gt 1) {
        [pscustomobject]@{
            SHA256 = $entry.Key
            Count = $entry.Value.Count
            Paths = @($entry.Value)
        }
    }
}

$inventory |
    ConvertTo-Json -Depth 6 |
    Set-Content "$Output\inventory.json"

$findings |
    ConvertTo-Json -Depth 6 |
    Set-Content "$Output\findings.json"

@($duplicates) |
    ConvertTo-Json -Depth 6 |
    Set-Content "$Output\duplicates.json"

$inventory |
    Export-Csv "$Output\inventory.csv" -NoTypeInformation

Write-Host ""
Write-Host "Audit collection complete."
Write-Host "Inventory: $Output\inventory.json"
Write-Host "Findings: $Output\findings.json"
Write-Host "Duplicates: $Output\duplicates.json"
Write-Host ""
Write-Host "No files were intentionally modified or deleted."
