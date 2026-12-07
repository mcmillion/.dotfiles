# Windows stand-in for `stow --no-folding`: symlinks each file of a package into $HOME.
# Needs Developer Mode (unprivileged symlinks). Usage: .\stow.ps1 [-D] claude wezterm
param(
  [switch]$D,
  [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)][string[]]$Packages
)
$ErrorActionPreference = 'Stop'
$conflicts = 0

foreach ($pkg in $Packages) {
  $root = Join-Path $PSScriptRoot $pkg.TrimEnd('\', '/')
  if (-not (Test-Path $root -PathType Container)) { throw "No such package: $pkg" }

  foreach ($src in Get-ChildItem $root -Recurse -File -Force) {
    $rel = $src.FullName.Substring($root.Length + 1)
    $dst = Join-Path $HOME $rel
    $item = Get-Item $dst -Force -ErrorAction SilentlyContinue
    $linked = $item -and $item.LinkType -eq 'SymbolicLink' -and $item.Target -eq $src.FullName

    if ($D) {
      if ($linked) { $item.Delete(); "unlinked $rel" }
      continue
    }
    if ($linked) { continue }

    $aside = $null
    if ($item) {
      $same = -not $item.LinkType -and
        (Get-FileHash $dst).Hash -eq (Get-FileHash $src.FullName).Hash
      if (-not $same) {
        Write-Warning "conflict, skipped: $dst"
        $conflicts++
        continue
      }
      $aside = "$dst.stow-tmp"
      Move-Item $dst $aside
    }

    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    cmd /c mklink "$dst" "$($src.FullName)" | Out-Null
    if ($LASTEXITCODE) {
      if ($aside) { Move-Item $aside $dst }
      throw "mklink failed for $dst (is Developer Mode on?)"
    }
    if ($aside) { Remove-Item $aside -Force }
    "linked $rel"
  }
}

exit [int]($conflicts -gt 0)
