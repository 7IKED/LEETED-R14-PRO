# ==============================================================================
# LΞΞ7ΞÐ™ R14 PRO — CS2 RUNTIME .LOG ANALYZER & UNKNOWN-BIND AUDITOR
# Analysiert CS2 console.log (-condebug) oder uebergebene .log-Dateien auf:
#   - Command buffer full (>64 KB Cbuf Overflow)
#   - Unknown command ''! (UTF-8 BOM Artefakt) & Unknown command: <alias>
#   - Valid options: 1 = Desktop, 2 = Classic (viewmodel_presetpos 0)
#   - +quickbuyradial usage Fehler
#   - Can't change 'fps_max' right now (Mid-Match fps_max Aufruf)
#   - 'X' can't follow 'Y' in the same input event (Source-2 Multi-Input Sperre)
#   - Excessive frame time (>50ms Input Handling / FileSystem Spike)
# ==============================================================================
param(
  [string]$LogPath = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\console.log"
)
$ErrorActionPreference = "Stop"

if (-not (Test-Path $LogPath)) {
  [ordered]@{
    logPath = $LogPath
    exists  = $false
    hint    = "Startoption -condebug in Steam LaunchOptions aktivieren fuer Live console.log Aufzeichnung."
  } | ConvertTo-Json -Depth 4
  exit 0
}

$lines = Get-Content $LogPath -Encoding UTF8
$categories = [ordered]@{
  cbufOverflow     = [System.Collections.Generic.List[string]]::new()
  bomEmptyCmd      = [System.Collections.Generic.List[string]]::new()
  unknownCmd       = [System.Collections.Generic.List[string]]::new()
  presetposInvalid = [System.Collections.Generic.List[string]]::new()
  quickbuyRadial   = [System.Collections.Generic.List[string]]::new()
  fpsMaxLocked     = [System.Collections.Generic.List[string]]::new()
  multiInputFilter = [System.Collections.Generic.List[string]]::new()
  inputSpikeMs     = [System.Collections.Generic.List[string]]::new()
}

# Engine-eigene harmlose CS2 Meldungen aus Valve gamemode_competitive.cfg / Panorama UI ausfiltern
$engineNoiseRx = "mp_weapons_glow_on_ground|single_player_pause|sellback"

for ($i = 0; $i -lt $lines.Count; $i++) {
  $l = $lines[$i]
  if ($l -match 'WARNING:\s*Command buffer full') { $categories.cbufOverflow.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match "Unknown command ''!|^Unknown command:\s*$") { $categories.bomEmptyCmd.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match "Unknown command[:\s]+'?([^'!]+)'?" -and $l -notmatch $engineNoiseRx) { $categories.unknownCmd.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match 'Valid options:\s*1\s*=\s*Desktop') { $categories.presetposInvalid.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match '\+quickbuyradial \[name_of_category\]') { $categories.quickbuyRadial.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match "Can't change 'fps_max' right now") { $categories.fpsMaxLocked.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match "can't follow .* in the same input event") { $categories.multiInputFilter.Add("L$($i+1): $($l.Trim())") }
  elseif ($l -match '^\s*(\d+\.\d+)ms\s+\d+\.\d+%\s+\d+\.\d+ms\s+Input Handling') {
    if ([double]$Matches[1] -gt 25.0) { $categories.inputSpikeMs.Add("L$($i+1): $($l.Trim())") }
  }
}

$counts = [ordered]@{}
$totalCfgIssues = 0
foreach ($k in $categories.Keys) {
  $counts[$k] = $categories[$k].Count
  $totalCfgIssues += $categories[$k].Count
}

[ordered]@{
  logPath        = $LogPath
  linesScanned   = $lines.Count
  totalCfgIssues = $totalCfgIssues
  clean          = ($totalCfgIssues -eq 0)
  counts         = $counts
  samples        = [ordered]@{
    cbufOverflow     = @($categories.cbufOverflow | Select-Object -First 5)
    bomEmptyCmd      = @($categories.bomEmptyCmd | Select-Object -First 5)
    unknownCmd       = @($categories.unknownCmd | Select-Object -First 10)
    presetposInvalid = @($categories.presetposInvalid | Select-Object -First 5)
    quickbuyRadial   = @($categories.quickbuyRadial | Select-Object -First 5)
    fpsMaxLocked     = @($categories.fpsMaxLocked | Select-Object -First 5)
    multiInputFilter = @($categories.multiInputFilter | Select-Object -First 5)
    inputSpikeMs     = @($categories.inputSpikeMs | Select-Object -First 5)
  }
} | ConvertTo-Json -Depth 5
