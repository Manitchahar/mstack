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

$SkillDirs = Get-ChildItem -LiteralPath $SkillsSrc -Directory
$conflicts = 0
Write-Host "Installing $($SkillDirs.Count) mstack skills from $SkillsSrc" -ForegroundColor Cyan

foreach ($t in $Targets) {
  [IO.Directory]::CreateDirectory($t) | Out-Null
  foreach ($s in $SkillDirs) {
    $dest = Join-Path $t $s.Name
    $item = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($item) {
      if (!$Copy -and $item.LinkType -and $item.Target -contains $s.FullName) { continue }
      Write-Warning "Preserving existing skill at $dest"
      $conflicts++
      continue
    }
    if ($Copy) {
      # Directory.Move fails if another installer has claimed the destination.
      $stage = Join-Path $t (".mstack-" + [guid]::NewGuid().ToString("N"))
      New-Item -ItemType Directory -Path $stage | Out-Null
      try {
        Copy-Item -LiteralPath $s.FullName -Destination $stage -Recurse
        [IO.Directory]::Move((Join-Path $stage $s.Name), $dest)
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

if ($conflicts) { throw "Skipped $conflicts existing paths. Review the warnings above." }
Write-Host "`nDone! Installed skills: $($SkillDirs.Name -join ', ')" -ForegroundColor Cyan
