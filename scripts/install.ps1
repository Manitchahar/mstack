param(
  [switch]$Copy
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

# Also discover any T3 Code Antigravity provider config/skills directories
$T3AgyRoot = Join-Path $env:USERPROFILE ".t3\userdata\providers\antigravity"
if (Test-Path $T3AgyRoot) {
  Get-ChildItem -Path $T3AgyRoot -Directory | ForEach-Object {
    $cfgSkills = Join-Path $_.FullName "config\skills"
    if (Test-Path (Join-Path $_.FullName "config")) {
      $Targets += $cfgSkills
    }
  }
}

$SkillDirs = Get-ChildItem -Path $SkillsSrc -Directory
Write-Host "Installing $($SkillDirs.Count) mstack skills from $SkillsSrc" -ForegroundColor Cyan

foreach ($t in $Targets) {
  New-Item -ItemType Directory -Force -Path $t | Out-Null
  foreach ($s in $SkillDirs) {
    $dest = Join-Path $t $s.Name
    if (Test-Path -LiteralPath $dest) {
      $item = Get-Item -LiteralPath $dest -Force
      if ($item.LinkType) {
        cmd /c rmdir "$dest" | Out-Null
      } else {
        Remove-Item -LiteralPath $dest -Recurse -Force
      }
    }
    if ($Copy) {
      Copy-Item -Path $s.FullName -Destination $dest -Recurse -Force
    } else {
      # Directory junction works on Windows without admin privileges
      cmd /c mklink /J "$dest" "$($s.FullName)" | Out-Null
    }
  }
  Write-Host "  Linked -> $t" -ForegroundColor Green
}

Write-Host "`nDone! Installed skills: $($SkillDirs.Name -join ', ')" -ForegroundColor Cyan
