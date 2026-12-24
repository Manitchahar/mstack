param(
  [switch]$Copy,
  # Back up and replace copied skills that differ from this checkout.
  [switch]$Update
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$SkillsSrc = Join-Path $RepoRoot "skills"

$CanonicalRoot = Join-Path $env:USERPROFILE ".agents\skills"
$Targets = @(
  $CanonicalRoot,
  (Join-Path $env:USERPROFILE ".claude\skills"),
  (Join-Path $env:USERPROFILE ".codex\skills"),
  (Join-Path $env:USERPROFILE ".gemini\antigravity\skills")
)

# Antigravity's skill scanner skips Windows NTFS junctions, so these targets
# must always receive real copied directories.
$CopyOnlyTargets = @(
  (Join-Path $env:USERPROFILE ".gemini\config\skills")
)

# Also discover any T3 Code Antigravity provider config/skills directories
$T3AgyRoot = Join-Path $env:USERPROFILE ".t3\userdata\providers\antigravity"
if (Test-Path $T3AgyRoot) {
  Get-ChildItem -Path $T3AgyRoot -Directory | ForEach-Object {
    $cfgSkills = Join-Path $_.FullName "config\skills"
    if (Test-Path (Join-Path $_.FullName "config")) {
      $CopyOnlyTargets += $cfgSkills
    }
  }
}

$Targets += $CopyOnlyTargets

function Test-DirEqual {
  param([string]$SrcDir, [string]$DstDir)
  $srcRoot = [IO.Path]::GetFullPath($SrcDir).TrimEnd('\') + '\'
  $dstRoot = [IO.Path]::GetFullPath($DstDir).TrimEnd('\') + '\'
  $srcFiles = @(Get-ChildItem -LiteralPath $SrcDir -File -Recurse | Sort-Object FullName)
  $dstFiles = @(Get-ChildItem -LiteralPath $DstDir -File -Recurse | Sort-Object FullName)
  if ($srcFiles.Count -ne $dstFiles.Count) { return $false }
  for ($i = 0; $i -lt $srcFiles.Count; $i++) {
    $relSrc = $srcFiles[$i].FullName.Substring($srcRoot.Length)
    $relDst = $dstFiles[$i].FullName.Substring($dstRoot.Length)
    if ($relSrc -ne $relDst) { return $false }
    if ((Get-FileHash -LiteralPath $srcFiles[$i].FullName -Algorithm SHA256).Hash -ne
        (Get-FileHash -LiteralPath $dstFiles[$i].FullName -Algorithm SHA256).Hash) {
      return $false
    }
  }
  return $true
}

$SkillDirs = Get-ChildItem -LiteralPath $SkillsSrc -Directory
$conflicts = 0
$BackupRoot = Join-Path $env:USERPROFILE (".mstack-backup\" + (Get-Date -Format "yyyyMMdd-HHmmss-fff"))
Write-Host "Installing $($SkillDirs.Count) mstack skills from $SkillsSrc" -ForegroundColor Cyan

foreach ($t in $Targets) {
  $useCopy = $Copy -or ($CopyOnlyTargets -contains $t)
  [IO.Directory]::CreateDirectory($t) | Out-Null
  foreach ($s in $SkillDirs) {
    $dest = Join-Path $t $s.Name
    $backup = $null
    $item = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($item) {
      $isOwnJunction = $item.LinkType -and ($item.Target -contains $s.FullName)
      if (!$useCopy -and $isOwnJunction) { continue }
      if ($useCopy -and $isOwnJunction) {
        [IO.Directory]::Delete($dest, $false)
      } elseif ($useCopy -and !$item.LinkType -and (Test-DirEqual $s.FullName $dest)) {
        continue
      } elseif ($Update -and $useCopy -and !$item.LinkType) {
        $backup = Join-Path (Join-Path $BackupRoot $t.Substring($env:USERPROFILE.Length).TrimStart('\')) $s.Name
      } else {
        Write-Warning "Preserving existing skill at $dest"
        $conflicts++
        continue
      }
    }
    if ($useCopy) {
      # Directory.Move fails if another installer has claimed the destination.
      $stage = Join-Path $t (".mstack-" + [guid]::NewGuid().ToString("N"))
      New-Item -ItemType Directory -Path $stage | Out-Null
      try {
        Copy-Item -LiteralPath $s.FullName -Destination $stage -Recurse
        if ($backup) {
          [IO.Directory]::CreateDirectory((Split-Path $backup -Parent)) | Out-Null
          [IO.Directory]::Move($dest, $backup)
        }
        try {
          [IO.Directory]::Move((Join-Path $stage $s.Name), $dest)
        } catch {
          if ($backup -and !(Test-Path -LiteralPath $dest)) { [IO.Directory]::Move($backup, $dest) }
          throw
        }
        if ($backup) { Write-Host "Updated $dest" }
      } finally {
        if ((Resolve-Path -LiteralPath $stage).Path -eq [IO.Path]::GetFullPath($stage) -and
            (Split-Path $stage -Parent) -eq $t -and !(Get-Item -Force -LiteralPath $stage).LinkType) {
          Remove-Item -LiteralPath $stage -Recurse -Force
        }
      }
    } else {
      # Directory junction works on Windows without admin privileges
      New-Item -ItemType Junction -Path $dest -Target $s.FullName | Out-Null
    }
  }
}

if (Test-Path -LiteralPath $BackupRoot) { Write-Host "Old copies saved in $BackupRoot" }
if ($conflicts) { throw "Skipped $conflicts existing paths. Review the warnings above." }
Write-Host "`nDone! Installed skills: $($SkillDirs.Name -join ', ')" -ForegroundColor Cyan
