param(
    [string]$SourceRoot = "assets\third_party\furniture and fixtures\.new 20260719"
)

$ErrorActionPreference = "Continue"
$resolvedRoot = (Resolve-Path -LiteralPath $SourceRoot).Path
$supportedExtensions = @(".zip", ".rar", ".7z", ".unitypackage", ".tar", ".gz")
$processed = [System.Collections.Generic.HashSet[string]]::new(
    [System.StringComparer]::OrdinalIgnoreCase
)
$results = [System.Collections.Generic.List[object]]::new()

function Get-ArchiveBaseName {
    param([System.IO.FileInfo]$Archive)

    if ($Archive.Name.EndsWith(".tar.gz", [System.StringComparison]::OrdinalIgnoreCase)) {
        return $Archive.Name.Substring(0, $Archive.Name.Length - 7)
    }
    return [System.IO.Path]::GetFileNameWithoutExtension($Archive.Name)
}

function Get-Archives {
    Get-ChildItem -LiteralPath $resolvedRoot -Recurse -File -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $supportedExtensions -contains $_.Extension.ToLowerInvariant()
        } |
        Sort-Object FullName
}

Write-Output "ARCHIVE_EXTRACTION_ROOT=$resolvedRoot"

for ($pass = 1; $pass -le 12; $pass++) {
    $archives = @(
        Get-Archives | Where-Object {
            -not $processed.Contains($_.FullName)
        }
    )

    if ($archives.Count -eq 0) {
        Write-Output "ARCHIVE_EXTRACTION_COMPLETE passes=$($pass - 1) processed=$($processed.Count)"
        break
    }

    Write-Output "ARCHIVE_EXTRACTION_PASS=$pass pending=$($archives.Count)"

    foreach ($archive in $archives) {
        [void]$processed.Add($archive.FullName)
        $baseName = Get-ArchiveBaseName -Archive $archive
        $destination = Join-Path $archive.DirectoryName "${baseName}_extracted"
        $marker = Join-Path $destination ".codex_extracted.ok"

        if (Test-Path -LiteralPath $marker) {
            Write-Output "SKIP_ALREADY_EXTRACTED=$($archive.FullName)"
            $results.Add([pscustomobject]@{
                Archive = $archive.FullName
                Destination = $destination
                Status = "Already extracted"
                ExitCode = 0
            })
            continue
        }

        New-Item -ItemType Directory -Path $destination -Force | Out-Null
        Write-Output "EXTRACT_START=$($archive.FullName)"
        & tar.exe -xf $archive.FullName -C $destination
        $exitCode = $LASTEXITCODE
        $extractedCount = @(
            Get-ChildItem -LiteralPath $destination -Recurse -File -Force -ErrorAction SilentlyContinue
        ).Count

        if ($exitCode -eq 0) {
            New-Item -ItemType File -Path $marker -Force | Out-Null
            $status = "Extracted"
        } elseif ($extractedCount -gt 0) {
            $status = "Partial"
        } else {
            $status = "Failed"
        }

        $results.Add([pscustomobject]@{
            Archive = $archive.FullName
            Destination = $destination
            Status = $status
            ExitCode = $exitCode
            ExtractedFiles = $extractedCount
        })
        Write-Output "EXTRACT_END status=$status exit=$exitCode files=$extractedCount archive=$($archive.FullName)"
    }

    if ($pass -eq 12) {
        Write-Output "ARCHIVE_EXTRACTION_MAX_PASSES_REACHED processed=$($processed.Count)"
    }
}

$summaryPath = Join-Path $resolvedRoot "_archive_extraction_summary.csv"
$results |
    Select-Object Archive, Destination, Status, ExitCode, ExtractedFiles |
    Export-Csv -LiteralPath $summaryPath -NoTypeInformation -Encoding utf8

Write-Output "ARCHIVE_EXTRACTION_SUMMARY=$summaryPath"
