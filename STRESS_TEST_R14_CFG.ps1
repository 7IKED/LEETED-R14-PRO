# ==============================================================================
# LEETED™ R14 PRO — STRESSTEST & SOURCE-2 RUNTIME VALIDATOR
# Prüft alle .cfg Dateien in cfg/valve.rc, cfg/leeted/core/*, cfg/leeted/*.cfg, cfg/user/*
# ==============================================================================
param(
  [string]$CfgRoot = "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg"
)
$ErrorActionPreference = "Stop"

$files = @(
  Get-Item "$CfgRoot\valve.rc"
  Get-ChildItem "$CfgRoot\leeted\core\*.cfg"
  Get-Item "$CfgRoot\leeted\R14.cfg","$CfgRoot\leeted\R14_STATE.cfg","$CfgRoot\leeted\R14_HELP.cfg","$CfgRoot\leeted\R14_FIXED_INPUT.cfg"
  Get-ChildItem "$CfgRoot\user\*.cfg"
)

$longAliases   = @()
$cheatConvars  = @()
$runtimeBinds  = @()
$brokenInfo    = @()
$orphanPlus    = @()

$cheatRx = '\b(cl_crosshair_screen_height|fov_cs_debug|weapon_accuracy_nospread|cl_crosshair_dynamic_spread_limit)\b'
$coreAliases = @{}

foreach ($f in $files) {
  $lines = Get-Content $f.FullName -Encoding UTF8
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $ln = $lines[$i]
    $t = $ln.Trim()
    if (-not $t -or $t -match '^//') { continue }

    if ($t -match $cheatRx) {
      $cheatConvars += "$($f.Name):$($i+1) -> $t"
    }
    if ($t -match '^alias\s+"?([^"\s]+)"?\s+"(.*)"$') {
      $aName = $Matches[1]; $aBody = $Matches[2]
      $coreAliases[$aName] = $aBody
      if ($t.Length -gt 320) {
        $longAliases += "$($f.Name):$($i+1) len=$($t.Length) [$aName]"
      }
      if ($aBody -match '\bbind\b' -and $f.DirectoryName -match 'core$') {
        $runtimeBinds += "$($f.Name):$($i+1) -> $t"
      }
    }
    if ($f.DirectoryName -match 'core$' -and $t -match '^(alias|bind|cl_|snd_|log_|r14_)') {
      $prev = if ($i -gt 0) { $lines[$i-1].Trim() } else { "" }
      if ($prev -notmatch '^//#info') {
        $brokenInfo += "$($f.Name):$($i+1) missing //#info -> $t"
      }
    }
  }
}

foreach ($k in $coreAliases.Keys) {
  if ($k.StartsWith("+")) {
    $minus = "-" + $k.Substring(1)
    if (-not $coreAliases.ContainsKey($minus)) {
      $orphanPlus += $k
    }
  }
}

$fixedRaw = Get-Content "$CfgRoot\leeted\R14_FIXED_INPUT.cfg" -Raw -Encoding UTF8
$requiredBindings = @(
  'bind "ins" "\+r14_ins_refresh"',
  'bind "home" "\+r14_pos1_faceit"',
  'bind "t" "r14_hand_toggle"',
  'bind "h" "r14_h_key_act"',
  'bind "r" "\+r14_reload_radar"',
  'bind "3" "\+r14_nade3"',
  'bind "4" "\+r14_nade4"',
  'bind "mwheelup" "\+r14_mwup"',
  'bind "mwheeldown" "\+r14_mwdown"',
  'cl_crosshair_friendly_warning 0',
  'cl_show_observer_crosshair 0',
  'snd_mute_losefocus false'
)
$missingReqs = @()
foreach ($rx in $requiredBindings) {
  if ($fixedRaw -notmatch $rx) { $missingReqs += $rx }
}

$res = [ordered]@{
  filesChecked  = $files.Count
  longAliases   = $longAliases.Count
  cheatConvars  = $cheatConvars.Count
  runtimeBinds  = $runtimeBinds.Count
  missingInfo   = $brokenInfo.Count
  orphanPlus    = $orphanPlus.Count
  missingReqs   = $missingReqs.Count
  passed        = ($longAliases.Count -eq 0 -and $cheatConvars.Count -eq 0 -and $runtimeBinds.Count -eq 0 -and $orphanPlus.Count -eq 0 -and $missingReqs.Count -eq 0)
  details       = [ordered]@{
    longAliases  = $longAliases
    cheatConvars = $cheatConvars
    runtimeBinds = $runtimeBinds
    brokenInfo   = $brokenInfo
    orphanPlus   = $orphanPlus
    missingReqs  = $missingReqs
  }
}
$res | ConvertTo-Json -Depth 5
if (-not $res.passed) { exit 1 }
