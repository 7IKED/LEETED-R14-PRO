# ==============================================================================
# LEETED™ R14 PRO — STRESSTEST & SOURCE-2 RUNTIME VALIDATOR
# BASELINE: R14-GOLD-2026-12-12 (Referenz: ENGINE_BASELINE_2026-12-12.md)
# Prüft alle .cfg Dateien in cfg/valve.rc, cfg/leeted/core/*, cfg/leeted/*.cfg, cfg/user/*
# ==============================================================================
param(
  [string]$CfgRoot = "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg"
)
$ErrorActionPreference = "Stop"

$files = @(
  Get-Item "$CfgRoot\valve.rc"
  if (Test-Path "$CfgRoot\autoexec.cfg") { Get-Item "$CfgRoot\autoexec.cfg" }
  Get-ChildItem "$CfgRoot\leeted\*.cfg" -File
  if (Test-Path "$CfgRoot\leeted\core") { Get-ChildItem "$CfgRoot\leeted\core\*.cfg" -File }
  Get-ChildItem "$CfgRoot\user\*.cfg" -File
  if (Test-Path "$CfgRoot\user\moddleview") { Get-ChildItem "$CfgRoot\user\moddleview\*.cfg" -File }
)

$longAliases    = @()
$cheatConvars   = @()
$runtimeBinds   = @()
$brokenInfo     = @()
$orphanPlus     = @()
$bomFiles       = @()
$oversizedFiles = @()
$logBugLines    = @()

$cheatRx = '\b(cl_crosshair_screen_height|fov_cs_debug|weapon_accuracy_nospread|cl_crosshair_dynamic_spread_limit)\b'
$coreAliases = @{}

foreach ($f in $files) {
  $rawBytes = [System.IO.File]::ReadAllBytes($f.FullName)
  if ($rawBytes.Length -ge 3 -and $rawBytes[0] -eq 0xEF -and $rawBytes[1] -eq 0xBB -and $rawBytes[2] -eq 0xBF) {
    $bomFiles += $f.Name
  }
  # Source-2 Cbuf Limit ist 65536 Bytes (64 KB) pro exec-Datei -> hartes Limit 50000 Bytes!
  if ($rawBytes.Length -gt 50000) {
    $oversizedFiles += "$($f.Name) ($($rawBytes.Length)B > 50000B)"
  }

  $lines = @(Get-Content $f.FullName -Encoding UTF8)
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $ln = $lines[$i]
    $t = $ln.Trim()
    if (-not $t -or $t -match '^//') { continue }

    if ($t -match $cheatRx -and $t -notmatch '\becho\b') {
      $cheatConvars += "$($f.Name):$($i+1) -> $t"
    }
    if ($t -notmatch '\becho\b') {
      if ($t -match '-quickbuyradial') { $logBugLines += "$($f.Name):$($i+1) -quickbuyradial -> $t" }
      if ($t -match 'viewmodel_presetpos\s+0\b') { $logBugLines += "$($f.Name):$($i+1) viewmodel_presetpos 0 -> $t" }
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
    if ($f.Name -ne 'autoexec.cfg') {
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
  'bind "n" "\+r14_n_jump_mode"',
  'bind "scancode17" "\+r14_n_jump_mode"',
  'bind "w" "\+r14_w_fwd"',
  'bind "scancode26" "\+r14_w_fwd"',
  'bind "t" "r14_hand_toggle"',
  'bind "h" "r14_h_key_act"',
  'bind "r" "\+r14_reload_radar"',
  'bind "3" "\+r14_nade3"',
  'bind "4" "\+r14_nade4"',
  'bind "mwheelup" "\+r14_mwup"',
  'bind "mwheeldown" "\+r14_mwdown"',
  'cl_crosshair_friendly_warning 0',
  'cl_show_observer_crosshair 0',
  'snd_mute_losefocus false',
  'cl_buywheel_donate_key 1',
  'cl_use_opens_buy_menu 0',
  'bind "enter" "r14_enter_act"',
  'unbind "f1"',
  'unbind "scancode58"',
  'unbind "f2"',
  'unbind "scancode59"',
  'bind "pause" "r14_f2_cur"',
  'bind "scancode72" "r14_f2_cur"',
  'bind "scrolllock" "r14_tablet_sync"',
  'bind "scancode71" "r14_tablet_sync"',
  'bm_open_reset'
)
$missingReqs = @()
foreach ($rx in $requiredBindings) {
  if ($fixedRaw -notmatch $rx) { $missingReqs += $rx }
}
$forbiddenMatches = @()
if ($fixedRaw -match 'bind\s+"[^"]+"\s+"\+jump_n"') {
  $forbiddenMatches += 'R14_FIXED_INPUT still binds +jump_n'
}
$insRaw = Get-Content "$CfgRoot\leeted\core\07_hud_ins.cfg" -Raw -Encoding UTF8
if ($insRaw -match 'alias\s+"?(\+|-)?r14_ins_refresh[^"\n]*"[^"\n]*\bscancode73\b') {
  $forbiddenMatches += '07_hud_ins.cfg rebinds scancode73 inside +r14_ins_refresh'
}
$buyRaw = Get-Content "$CfgRoot\leeted\core\08_buy_eco.cfg" -Raw -Encoding UTF8
if ($buyRaw -notmatch 'alias\s+"?bm_open_reset"?\s+"[^"]*alias bm_open_main bm_main\b') {
  $missingReqs += '08_buy_eco: bm_open_reset must restore alias bm_open_main bm_main'
}

# ==============================================================================
# SOURCE-2 ALIAS STATE-MACHINE SIMULATOR (alle 10 R14 PRO Vertraege)
# ==============================================================================
$sim = [ordered]@{
  aliases = @{}
  binds   = @{}
  cvars   = @{}
  events  = [System.Collections.Generic.List[string]]::new()
  depth   = 0
  execSeen = @{}
}

function Split-CfgStatements([string]$s) {
  $list = [System.Collections.Generic.List[string]]::new()
  $sb = [System.Text.StringBuilder]::new()
  $inQ = $false
  for ($i = 0; $i -lt $s.Length; $i++) {
    $ch = $s[$i]
    if ($ch -eq '"') { $inQ = -not $inQ; [void]$sb.Append($ch) }
    elseif ($ch -eq ';' -and -not $inQ) {
      $item = $sb.ToString().Trim()
      if ($item) { $list.Add($item) }
      $sb.Clear() | Out-Null
    } else {
      [void]$sb.Append($ch)
    }
  }
  $last = $sb.ToString().Trim()
  if ($last) { $list.Add($last) }
  return $list
}

function Exec-CfgCmd([string]$stmt) {
  $t = $stmt.Trim()
  if (-not $t -or $t.StartsWith('//')) { return }
  $sim.depth++
  if ($sim.depth -gt 48) { throw "Recursion overflow executing: $t" }
  try {
    foreach ($part in (Split-CfgStatements $t)) {
      if (-not $part -or $part.StartsWith('//')) { continue }
      if ($part -match '^alias\s+"?([^"\s]+)"?\s+"(.*)"$') {
        $sim.aliases[$Matches[1].ToLower()] = $Matches[2]
      } elseif ($part -match '^alias\s+"?([^"\s]+)"?\s+(\S+)$') {
        $sim.aliases[$Matches[1].ToLower()] = $Matches[2]
      } elseif ($part -match '^bind\s+"?([^"\s]+)"?\s+"(.*)"$') {
        $sim.binds[$Matches[1].ToLower()] = $Matches[2]
      } elseif ($part -match '^bind\s+"?([^"\s]+)"?\s+(\S+)$') {
        $sim.binds[$Matches[1].ToLower()] = $Matches[2]
      } elseif ($part -match '^exec\s+"?([^"\s;]+)"?$') {
        $rel = $Matches[1].Replace('/', '\')
        $target = Join-Path $CfgRoot $rel
        if (-not (Test-Path $target) -and -not $target.EndsWith('.cfg')) { $target += '.cfg' }
        if (Test-Path $target) {
          if ($sim.execSeen.ContainsKey($target) -and $sim.depth -gt 4) {
            $sim.events.Add("exec:$rel")
          } else {
            $sim.execSeen[$target] = $true
            foreach ($line in (Get-Content $target -Encoding UTF8)) {
              $lt = $line.Trim()
              if ($lt -and -not $lt.StartsWith('//')) { Exec-CfgCmd $lt }
            }
          }
        } else {
          $sim.events.Add("exec_missing:$rel")
        }
      } else {
        $toks = $part -split '\s+', 2
        $head = $toks[0].ToLower()
        if ($sim.aliases.ContainsKey($head)) {
          $sim.events.Add("alias:$head")
          Exec-CfgCmd $sim.aliases[$head]
        } else {
          # Unbekannter eigener Alias zur Laufzeit = "Unknown command" Spam / toter Pfad
          if ($head -match $script:customAliasRx -and $head -notmatch $script:engineCmdRx) {
            $script:unknownRuntime[$head] = $true
          }
          if ($toks.Count -eq 2 -and $head -notmatch '^echo$') {
            $sim.cvars[$head] = $toks[1].Trim('"')
          }
          $sim.events.Add($part)
        }
      }
    }
  } finally {
    $sim.depth--
  }
}

function Press-Key([string]$key) {
  $b = $sim.binds[$key.ToLower()]
  if (-not $b) { throw "Key not bound: $key" }
  $sim.events.Add("KEY_DOWN:$key=>$b")
  Exec-CfgCmd $b
  return $b
}
function Release-Key([string]$key, [string]$downBind) {
  if ($downBind -and $downBind.StartsWith('+')) {
    $relCmd = '-' + $downBind.Substring(1)
    $sim.events.Add("KEY_UP:$key=>$relCmd")
    Exec-CfgCmd $relCmd
  }
}

#//#info (customAliasRx | Praefixe eigener LEETED-Aliase; engineCmdRx = echte CS2-Befehle mit aehnlichem Praefix)
$script:customAliasRx = '^[+-]?(r1\d_|bm_|hh_|sp_s|act_|q_|quick_|best_weapon|look\d|av_|hud_|cross_|color_|sens_|sensmode|jump_check|buy_|use_buy|notes_|notes\b|qy|r14|r13|r12|r11|r10)'
$script:engineCmdRx   = '^(sensitivity|sensitivity_y_scale|hud_scaling|buy_stamps|buymenu)$'
$script:unknownRuntime = @{}

Exec-CfgCmd "exec valve.rc"
$simFailures = [System.Collections.Generic.List[string]]::new()

function Assert-Sim([string]$name, [bool]$cond, [string]$diag = "") {
  if (-not $cond) { $simFailures.Add("${name}: $diag") }
}

# 0. COLD-BOOT CHECKS: ALT vor erstem Q/E + alle opt_* aus R14_STATE_2 + 1-Action-per-Event Jump/Duck + menu
$kColdAlt = Press-Key "alt"; Release-Key "alt" $kColdAlt
Assert-Sim "00a_ColdBoot_ALT_before_EQ" ($script:unknownRuntime.Count -eq 0) ($script:unknownRuntime.Keys -join ",")
foreach ($optReq in @('opt_extra_tick_0','opt_ragdolls_kills_0','opt_kontrast_verdeckung_1','opt_nvidia_reflex_2','opt_hfr_hdr_0','opt_video_preset_2','donate_key_95','donate_on_0')) {
  Assert-Sim "00b_State2_Loaded_$optReq" ($sim.aliases.ContainsKey($optReq)) "missing $optReq"
}
Assert-Sim "00c_NoDuckJump_PureSilent" (
  $sim.aliases['r14_jmp_silent_dn'] -eq '+jump' -and
  $sim.aliases['r14_jmp_silent_up'] -eq '-jump' -and
  $sim.aliases['r14_jmp_duck_dn']   -eq '+jump' -and
  $sim.aliases['r14_jmp_duck_up']   -eq '-jump'
) "silent=$($sim.aliases['r14_jmp_silent_dn']) legacyDuck=$($sim.aliases['r14_jmp_duck_dn'])"
Exec-CfgCmd "menu"
Assert-Sim "00d_Menu_Infoconsole" ($sim.aliases.ContainsKey('exec_main_menu') -and $script:unknownRuntime.Count -eq 0) ($script:unknownRuntime.Keys -join ",")

# 1. Q allein = Pistole + Release -> best_weapon
$sim.events.Clear()
$kq = Press-Key "q"
$afterDown = @($sim.events)
$downSlots = @($afterDown | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "01_Q_alone_pistol" ($downSlots.Count -gt 0 -and $downSlots[-1] -eq "slot2") ($afterDown -join ",")
Release-Key "q" $kq
$afterUp = @($sim.events)
$upSlots = @($afterUp | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "01_Q_release_best" (($afterUp -contains "alias:best_weapon") -and $upSlots.Count -gt 0 -and $upSlots[-1] -eq "slot1") ($afterUp -join ",")

# 2. Q + MWheelUp -> Pistole bleibt dauerhaft (q_cancel)
$sim.events.Clear()
$kq = Press-Key "q"
$kmw = Press-Key "mwheelup"
Release-Key "mwheelup" $kmw
$sim.events.Clear()
Release-Key "q" $kq
$ev2 = @($sim.events)
Assert-Sim "02_Q_MWUp_latch" (($ev2 -notcontains "alias:best_weapon") -and ($ev2 -notcontains "slot1") -and ($ev2 -notcontains "slot3")) ($ev2 -join ",")

# 3. SPACE allein = kein Waffenwechsel + Sens 0.41 -> Release 0.33 | Shoot mouse1 = sticky 0.205 bis SPACE/Q/W
$sim.events.Clear()
$ksp = Press-Key "space"
$ev3sp = @($sim.events)
$ev3spSlots = @($ev3sp | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "03a_SPACE_no_weapon_switch" ($ev3spSlots.Count -eq 0) ($ev3sp -join ",")
Assert-Sim "03b_SPACE_sens_0405" ($sim.cvars['sensitivity'] -eq '0.405' -and $sim.cvars['sensitivity_y_scale'] -eq '1.5') "sens=$($sim.cvars['sensitivity']) y=$($sim.cvars['sensitivity_y_scale'])"
$km1a = Press-Key "mouse1"
Assert-Sim "03c_Shoot_sens_0205" ($sim.cvars['sensitivity'] -eq '0.205') "sens=$($sim.cvars['sensitivity'])"
Release-Key "mouse1" $km1a
Assert-Sim "03d_Shoot_release_while_SPACE_stays_0205" ($sim.cvars['sensitivity'] -eq '0.205') "sens=$($sim.cvars['sensitivity'])"
Release-Key "space" $ksp
$stays0205 = ($sim.cvars['sensitivity'] -eq '0.205')
$ksp3e = Press-Key "space"
$is0405 = ($sim.cvars['sensitivity'] -eq '0.405')
Release-Key "space" $ksp3e
$is033 = ($sim.cvars['sensitivity'] -eq '0.33')
Assert-Sim "03e_SPACE_release_then_press_resets_0405_to_033" ($stays0205 -and $is0405 -and $is033) "stays=$stays0205 0405=$is0405 033=$is033 cur=$($sim.cvars['sensitivity'])"
$km1b = Press-Key "mouse1"
Assert-Sim "03f_Stand_Shoot_sens_0205" ($sim.cvars['sensitivity'] -eq '0.205') "sens=$($sim.cvars['sensitivity'])"
Release-Key "mouse1" $km1b
Assert-Sim "03g_Stand_Shoot_release_stays_0205" ($sim.cvars['sensitivity'] -eq '0.205') "sens=$($sim.cvars['sensitivity'])"
$kq3h = Press-Key "q"; Release-Key "q" $kq3h
$qReset033 = ($sim.cvars['sensitivity'] -eq '0.33')
$ksp3h = Press-Key "space"
$kq3h2 = Press-Key "q"; Release-Key "q" $kq3h2
$spQStays0405 = ($sim.cvars['sensitivity'] -eq '0.405')
Release-Key "space" $ksp3h
Assert-Sim "03h_Fire_then_Q_resets_033_and_SPACE_Q_stays_0405" ($qReset033 -and $spQStays0405 -and $sim.cvars['sensitivity'] -eq '0.33') "q=$qReset033 spQ=$spQStays0405 cur=$($sim.cvars['sensitivity'])"
$km1c = Press-Key "mouse1"; Release-Key "mouse1" $km1c
$kw3i = Press-Key "w"; Release-Key "w" $kw3i
$wReset033 = ($sim.cvars['sensitivity'] -eq '0.33')
$ksp3i = Press-Key "space"
$kw3i2 = Press-Key "w"; Release-Key "w" $kw3i2
$spWStays0405 = ($sim.cvars['sensitivity'] -eq '0.405')
Release-Key "space" $ksp3i
Assert-Sim "03i_Fire_then_W_resets_033_and_SPACE_W_stays_0405" ($wReset033 -and $spWStays0405 -and $sim.cvars['sensitivity'] -eq '0.33') "w=$wReset033 spW=$spWStays0405 cur=$($sim.cvars['sensitivity'])"

# 4. Q=Pistole (+E=Messer<->Pistole) | Q+SPACE & SPACE+Q=Messer (bleibt bis beide los) + E=Switch Pistole<->Messer
$kq = Press-Key "q"
$sim.events.Clear(); $ke = Press-Key "e"; $ev4qe1 = @($sim.events); Release-Key "e" $ke
$ev4qe1Slots = @($ev4qe1 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04a_Q_E_to_knife" (($ev4qe1Slots -contains "slot3") -and ($ev4qe1 -contains "+lookatweapon")) ($ev4qe1 -join ",")
$sim.events.Clear(); $ke = Press-Key "e"; $ev4qe2 = @($sim.events); Release-Key "e" $ke
$ev4qe2Slots = @($ev4qe2 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04b_Q_E_back_to_pistol" (($ev4qe2Slots -contains "slot2") -and -not ($ev4qe2 -contains "+lookatweapon")) ($ev4qe2 -join ",")
Release-Key "q" $kq

# 4c..4g (v1.33.7.010): SPACE dann Q = direkt Messer | E wechselt auf Pistole/Messer | Release Q -> SOFORT best_weapon (SPACE bleibt 0.405/ROT) | Release SPACE -> 0.33/WEISS
$ksp = Press-Key "space"
$sim.events.Clear(); $kq = Press-Key "q"; $ev4sq = @($sim.events)
$ev4sqSlots = @($ev4sq | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04c_SPACE_then_Q_draws_knife" ($ev4sqSlots.Count -gt 0 -and $ev4sqSlots[-1] -eq "slot3") ($ev4sq -join ",")
$sim.events.Clear(); $ke = Press-Key "e"; $ev4sqe1 = @($sim.events); Release-Key "e" $ke
$ev4sqe1Slots = @($ev4sqe1 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04d_SPACE_Q_E_to_pistol_no_look" (($ev4sqe1Slots -contains "slot2") -and -not ($ev4sqe1 -contains "+lookatweapon")) ($ev4sqe1 -join ",")
$sim.events.Clear(); $ke = Press-Key "e"; $ev4sqe2 = @($sim.events); Release-Key "e" $ke
$ev4sqe2Slots = @($ev4sqe2 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04e_SPACE_Q_E_back_to_knife_with_C4_look" (($ev4sqe2Slots -contains "slot3") -and ($ev4sqe2 -contains "+lookatweapon")) ($ev4sqe2 -join ",")
$sim.events.Clear(); Release-Key "q" $kq; $ev4qrel = @($sim.events)
$ev4qrelSlots = @($ev4qrel | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04f_SPACE_Q_Q_up_returns_best_weapon_keeps_SPACE_red" (($ev4qrel -contains "alias:best_weapon") -and ($ev4qrelSlots[-1] -eq "slot1") -and ($sim.cvars['cl_hud_color'] -eq '6') -and ($sim.cvars['sensitivity'] -eq '0.405')) ($ev4qrel -join ",")
$sim.events.Clear(); Release-Key "space" $ksp; $ev4sprel = @($sim.events)
Assert-Sim "04g_SPACE_up_after_Q_up_no_reswitch_resets_033_white" (($ev4sprel -notcontains "alias:best_weapon") -and ($sim.cvars['cl_hud_color'] -eq '2') -and ($sim.cvars['sensitivity'] -eq '0.33')) ($ev4sprel -join ",")

# 4h..4j: Q dann SPACE = Messer | umgekehrte Loslass-Reihenfolge (erst SPACE -> Messer bleibt, dann Q -> best_weapon)
$kq = Press-Key "q"
$sim.events.Clear(); $ksp = Press-Key "space"; $ev4qs = @($sim.events)
$ev4qsSlots = @($ev4qs | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04h_Q_then_SPACE_draws_knife" ($ev4qsSlots.Count -gt 0 -and $ev4qsSlots[-1] -eq "slot3") ($ev4qs -join ",")
$sim.events.Clear(); Release-Key "space" $ksp; $ev4sp1st = @($sim.events)
$ev4sp1stSlots = @($ev4sp1st | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04i_Q_SPACE_stays_pistol_while_Q" ($ev4sp1stSlots.Count -gt 0 -and $ev4sp1stSlots[-1] -eq "slot2" -and ($ev4sp1st -notcontains "alias:best_weapon") -and ($ev4sp1st -notcontains "slot1")) ($ev4sp1st -join ",")
$sim.events.Clear(); Release-Key "q" $kq; $ev4q2nd = @($sim.events)
Assert-Sim "04j_Q_SPACE_restores_on_Q_up" ($ev4q2nd -contains "alias:best_weapon") ($ev4q2nd -join ",")
$sim.events.Clear(); $ksp4k = Press-Key "space"; $sim.events.Clear(); Release-Key "space" $ksp4k; $ev4k = @($sim.events)
Assert-Sim "04k_SPACE_alone_up_restores_best_weapon" ($ev4k -contains "alias:best_weapon") ($ev4k -join ",")
$kq4l = Press-Key "q"; $ksp4l = Press-Key "space"; $km14l = Press-Key "mouse1"; Release-Key "mouse1" $km14l
$sim.events.Clear(); Release-Key "space" $ksp4l; $ev4lSp = @($sim.events)
$sim.events.Clear(); Release-Key "q" $kq4l; $ev4lQ = @($sim.events)
$kw4lClean = Press-Key "w"; Release-Key "w" $kw4lClean
Assert-Sim "04l_Q_SPACE_Fire_locks_best_weapon" (($ev4lSp -notcontains "alias:best_weapon") -and ($ev4lQ -notcontains "alias:best_weapon") -and ($ev4lQ -notcontains "slot1")) ("sp=" + ($ev4lSp -join ",") + "|q=" + ($ev4lQ -join ","))

# 5. E + W / SHIFT / Sneak-Latch = Nur Tueren (+use / -use, kein buymenu)
foreach ($ctx in @("w", "shift")) {
  $sim.events.Clear()
  $kc = Press-Key $ctx
  $sim.events.Clear()
  $ke = Press-Key "e"
  $ev5 = @($sim.events)
  Assert-Sim "05_E_with_${ctx}_door_only" (($ev5 -contains "+use") -and -not ($ev5 -contains "buymenu") -and ($sim.cvars['cl_use_opens_buy_menu'] -eq "0")) ($ev5 -join ",")
  $sim.events.Clear()
  Release-Key "e" $ke
  Assert-Sim "05_E_with_${ctx}_release_use" (@($sim.events) -contains "-use") (@($sim.events) -join ",")
  Release-Key $ctx $kc
}

# 6. E stehend: KEIN buymenu, cl_use_opens_buy_menu=0, Hold=C4>Decoy>Flash>Messer+LookOn, Release=Smoke (+Fallback)+LookOff (ohne Q!)
$sim.events.Clear()
$ke = Press-Key "e"
$ev6dn = @($sim.events)
$ev6dnSlots = @($ev6dn | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "06a_E_stand_no_buymenu_C4_Flash_Smoke_prio_look" (($ev6dn -contains "+use") -and ($ev6dn -contains "+lookatweapon") -and -not ($ev6dn -contains "buymenu") -and ($ev6dnSlots -join ',' -eq 'slot3,slot8,slot7,slot5')) ($ev6dn -join ",")
$sim.events.Clear()
Release-Key "e" $ke
$ev6up = @($sim.events)
$ev6upSlots = @($ev6up | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "06b_E_stand_release_Decoy_Wpn_prio_lookoff" (($ev6up -contains "-use") -and ($ev6up -contains "-lookatweapon") -and ($ev6upSlots -join ',' -eq 'slot3,slot2,slot1,slot9')) ($ev6up -join ",")

# B oeffnet & schliesst weiter Buymenu + Deadlock-Reset + rdygo (Decoy/Smoke/Messer)
$sim.events.Clear()
$kb = Press-Key "b"
$ev6c = @($sim.events)
Assert-Sim "06c_B_buymenu_open" ($ev6c -contains "buymenu") ($ev6c -join ",")
$sim.events.Clear()
Release-Key "b" $kb
$ev6d = @($sim.events)
$ev6dSlots = @($ev6d | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "06d_B_buymenu_close" ($ev6d -contains "gameui_hide") ($ev6d -join ",")
Assert-Sim "06f_B_deadlock_reset_and_postbuy" (($ev6c -contains "alias:bm_open_reset") -and ($ev6d -contains "gameui_hide") -and ($ev6dSlots -join ',' -eq 'slot3,slot8,slot9')) ("dn=" + ($ev6c -join ",") + "|up=" + ($ev6d -join ","))

# 7. Taste N allein = Status-Konsole (kein Jump/Duck) + ALT+N = 5-Stufen Sensitivity-Zyklus (Press-Preview / Release-Apply)
$sim.events.Clear()
$kn = Press-Key "n"
$ev7a = @($sim.events)
Assert-Sim "07_N_status_console_nojump_noduck" (($ev7a -contains "showconsole") -and ($ev7a -notcontains "+jump") -and ($ev7a -notcontains "+duck")) ($ev7a -join ",")
$sim.events.Clear()
Release-Key "n" $kn
Assert-Sim "07_N_release_hideconsole" (@($sim.events) -contains "hideconsole") (@($sim.events) -join ",")
$kaltN = Press-Key "alt"
$sim.events.Clear(); $knA1 = Press-Key "n"; $evNA1p = @($sim.events)
$sim.events.Clear(); Release-Key "n" $knA1; $evNA1r = @($sim.events)
Assert-Sim "07b_ALT_N_M1_Fix0205" (($evNA1p -contains "alias:r14_altn_prev_m1") -and ($sim.cvars['sensitivity'] -eq '0.205')) "sens=$($sim.cvars['sensitivity'])"
for ($m = 0; $m -lt 4; $m++) { $knM = Press-Key "n"; Release-Key "n" $knM }
Assert-Sim "07c_ALT_N_M5_BackToDyn" ($sim.aliases['r14_altn_state'] -eq 'r14_altn_msg_m5') "state=$($sim.aliases['r14_altn_state'])"
Release-Key "alt" $kaltN

# 8. B = Reines Hold-Kaufmenue (kein +jump, kein +duck, kein versehentliches B+SPACE Invertieren!)
$sim.events.Clear(); $kb = Press-Key "b"; $ev8b = @($sim.events)
Assert-Sim "08a_B_pure_hold_buymenu" (($ev8b -contains "buymenu") -and ($ev8b -notcontains "+jump") -and ($ev8b -notcontains "+duck")) ($ev8b -join ",")
$sim.events.Clear(); Release-Key "b" $kb; $ev8bUp = @($sim.events)
Assert-Sim "08b_B_release_close" ($ev8bUp -contains "gameui_hide") ($ev8bUp -join ",")

# 8c. User-Sens-Profil (0.205 Schuss sticky / W->0.33 / 0.405 NUR SPACE + Alt/Neu Umschalt-Test!)
$sim.events.Clear(); $km1 = Press-Key "mouse1"; $evM1d = @($sim.events)
Assert-Sim "08c_Shoot_Sens0205_NoForcedDot" (($sim.cvars['sensitivity'] -eq '0.205') -and ($sim.cvars['cl_crosshairsize'] -ne '0')) "sens=$($sim.cvars['sensitivity']) size=$($sim.cvars['cl_crosshairsize'])"
$sim.events.Clear(); Release-Key "mouse1" $km1
$stays0205_8d = ($sim.cvars['sensitivity'] -eq '0.205')
$kw8d = Press-Key "w"; Release-Key "w" $kw8d
Assert-Sim "08d_AfterShoot_Stays0205_ThenWResets033" ($stays0205_8d -and $sim.cvars['sensitivity'] -eq '0.33') "afterRel=$stays0205_8d afterW=$($sim.cvars['sensitivity'])"
$kspR = Press-Key "space"
Assert-Sim "08f_SPACE_Sens0405" ($sim.cvars['sensitivity'] -eq '0.405') "sens=$($sim.cvars['sensitivity'])"
Release-Key "space" $kspR
Assert-Sim "08g_SPACE_Release_Always033" ($sim.cvars['sensitivity'] -eq '0.33') "sens=$($sim.cvars['sensitivity'])"
Exec-CfgCmd "opt_preset_v007_old"
$kspOld = Press-Key "space"; $oldSens = $sim.cvars['sensitivity']; Release-Key "space" $kspOld
Exec-CfgCmd "opt_preset_v008_new"
$kspNew = Press-Key "space"; $newSens = $sim.cvars['sensitivity']; Release-Key "space" $kspNew
Assert-Sim "08h_PresetToggle_Old041_New0405" ($oldSens -eq '0.41' -and $newSens -eq '0.405' -and $sim.cvars['sensitivity'] -eq '0.33') "old=$oldSens new=$newSens rel=$($sim.cvars['sensitivity'])"

# 9. SPACE+SHIFT Smart-Toggle (Fall A & Fall B): 1x SHIFT stoppt trotz SPACE, 2. SHIFT = Toggle AN, Schuss/SPACE-Up/3.SHIFT = sofort AUS!
$ksp = Press-Key "space"
$ksh1 = Press-Key "shift"
$sim.events.Clear(); Release-Key "shift" $ksh1
Assert-Sim "09a0_FallA_1xSHIFT_stops_despite_SPACE" ($sim.events -contains "-sprint") ($sim.events -join ",")
$sim.events.Clear(); $ksh2 = Press-Key "shift"
Assert-Sim "09a_SPACE_2xSHIFT_latch" ($sim.events -contains "+sprint") ($sim.events -join ",")
$sim.events.Clear(); Release-Key "shift" $ksh2
Assert-Sim "09a2_SPACE_2xSHIFT_stays_on_SHIFT_up" (-not ($sim.events -contains "-sprint")) ($sim.events -join ",")
# While Sneak-Latch active, E must ONLY +use (door mode)
$sim.events.Clear()
$keSnk = Press-Key "e"; $ev5snk = @($sim.events); Release-Key "e" $keSnk
Assert-Sim "05c_E_with_sneak_latch_door_only" (($ev5snk -contains "+use") -and -not ($ev5snk -contains "buymenu")) ($ev5snk -join ",")
# Initiales SPACE-Loslassen nach SPACE+2xSHIFT haelt Dauer-Schleichen FREIHAND AN; naechster SPACE oder 3. SHIFT oder Schuss beendet sofort!
$sim.events.Clear(); Release-Key "space" $ksp
Assert-Sim "09b_SPACE_2xSHIFT_stays_ON_on_initial_SPACE_up" (-not ($sim.events -contains "-sprint")) ($sim.events -join ",")
$kspNext = Press-Key "space"; $sim.events.Clear(); Release-Key "space" $kspNext
Assert-Sim "09b2_SPACE_2xSHIFT_exits_on_next_SPACE" ($sim.events -contains "-sprint") ($sim.events -join ",")

# Fall B: SHIFT schon gedrueckt -> SPACE -> SHIFT loslassen (-sprint + scharf) -> 2. SHIFT = Toggle AN -> SPACE Loslassen haelt AN -> 3. SHIFT = AUS!
$kshB1 = Press-Key "shift"; $kspB = Press-Key "space"
$sim.events.Clear(); Release-Key "shift" $kshB1
Assert-Sim "09c_FallB_SHIFT_then_SPACE_release_stops" ($sim.events -contains "-sprint") ($sim.events -join ",")
$kshB2 = Press-Key "shift"
$sim.events.Clear(); Release-Key "shift" $kshB2
Assert-Sim "09c2_FallB_2nd_SHIFT_latches_ON" (-not ($sim.events -contains "-sprint")) ($sim.events -join ",")
$sim.events.Clear(); Release-Key "space" $kspB
Assert-Sim "09c3_FallB_SPACE_release_keeps_handsfree_ON" (-not ($sim.events -contains "-sprint")) ($sim.events -join ",")
$sim.events.Clear(); $kshB3 = Press-Key "shift"; $ev9p = @($sim.events); Release-Key "shift" $kshB3
Assert-Sim "09d_Sneak_Latch_clears_on_3rd_SHIFT" ($ev9p -contains "-sprint") ($ev9p -join ",")

# ALT+SHIFT Latch wird beendet durch Schuss (mouse1) ODER SPACE-Release
$kaltS = Press-Key "alt"; $kshA = Press-Key "shift"; Release-Key "shift" $kshA; Release-Key "alt" $kaltS
$sim.events.Clear(); $km1s = Press-Key "mouse1"; Release-Key "mouse1" $km1s
Assert-Sim "09e_ALT_SHIFT_clears_on_shoot" (($sim.events -contains "+attack") -and ($sim.events -notcontains "-sprint") -and ($sim.aliases["r14_shoot_sneak_hook"] -eq "noop")) ($sim.events -join ",")

$kaltS2 = Press-Key "alt"; $kshA2 = Press-Key "shift"; Release-Key "shift" $kshA2; Release-Key "alt" $kaltS2
$kspS2 = Press-Key "space"; $sim.events.Clear(); Release-Key "space" $kspS2
Assert-Sim "09f_ALT_SHIFT_clears_on_SPACE_release" ($sim.events -contains "-sprint") ($sim.events -join ",")

# 10. SPACE+W+MWUp = Messer, MWheelDown=+jump, idle MWUp=+reload, ALT=Donate-Buy, EINFG=Console+Refresh
$ksp = Press-Key "space"; $kw = Press-Key "w"
$sim.events.Clear()
$kmw = Press-Key "mwheelup"
Assert-Sim "10a_SPACE_W_MWUp_knife" ($sim.events -contains "slot3") ($sim.events -join ",")
Release-Key "mwheelup" $kmw; Release-Key "w" $kw; Release-Key "space" $ksp

# Umgekehrte Reihenfolge: erst W halten, dann SPACE, dann MWUp
$kw = Press-Key "w"; $ksp = Press-Key "space"
$sim.events.Clear()
$kmw = Press-Key "mwheelup"
Assert-Sim "10a2_W_then_SPACE_MWUp_knife" ($sim.events -contains "slot3") ($sim.events -join ",")
Release-Key "mwheelup" $kmw; Release-Key "space" $ksp; Release-Key "w" $kw

# Token-#1 Sub-Tick Check fuer W & CTRL
Assert-Sim "10f_Token1_W_forward" ($sim.aliases['+r14_w_fwd'] -match '^\+forward\b' -and $sim.aliases['-r14_w_fwd'] -match '^-forward\b') $sim.aliases['+r14_w_fwd']
Assert-Sim "10f_Token1_CTRL_duck" ($sim.aliases['+ctrl_duck'] -match '^\+duck\b' -and $sim.aliases['-ctrl_duck'] -match '^-duck\b') $sim.aliases['+ctrl_duck']

$sim.events.Clear()
$kmwIdle = Press-Key "mwheelup"
$ev10b = @($sim.events)
Release-Key "mwheelup" $kmwIdle
Assert-Sim "10b_Idle_MWUp_reload_only" (($ev10b -contains "+reload") -and -not ($ev10b -contains "slot3")) ($ev10b -join ",")

$sim.events.Clear()
$kmwDnIdle = Press-Key "mwheeldown"
Assert-Sim "10c1_MWDown_idle_NO_jump" (-not ($sim.events -contains "+jump")) ($sim.events -join ",")
Release-Key "mwheeldown" $kmwDnIdle

$kspMW = Press-Key "space"
$sim.events.Clear()
$kmwDnSp = Press-Key "mwheeldown"
Assert-Sim "10c2_MWDown_while_SPACE_jump" ($sim.events -contains "+jump") ($sim.events -join ",")
Release-Key "mwheeldown" $kmwDnSp
Release-Key "space" $kspMW

$sim.events.Clear(); Exec-CfgCmd "+vol"
Assert-Sim "10g1_Vol_plus_033" ($sim.cvars['volume'] -eq '0.33') "vol=$($sim.cvars['volume'])"
$sim.events.Clear(); Exec-CfgCmd "-vol"
Assert-Sim "10g2_Vol_minus_022" ($sim.cvars['volume'] -eq '0.22') "vol=$($sim.cvars['volume'])"
$sim.events.Clear(); $kent = Press-Key "enter"
Assert-Sim "10g3_ENTER_TeamChat" ($sim.events -contains "messagemode2" -and -not ($sim.events -contains "messagemode")) ($sim.events -join ",")
Release-Key "enter" $kent
$kaltE = Press-Key "alt"; $sim.events.Clear(); $kentA = Press-Key "enter"
Assert-Sim "10g4_ALT_ENTER_AllChat" ($sim.events -contains "messagemode") ($sim.events -join ",")
Release-Key "enter" $kentA; Release-Key "alt" $kaltE

# 10g5. Arrow Press|Release Tactical Calls (Block-Schrift) + Buy/RCTRL Solo + Up-Combo + 180-Turn + Lineup CH
$sim.events.Clear(); $kaUp1 = Press-Key "uparrow"; $evUp1 = @($sim.events)
$sim.events.Clear(); Release-Key "uparrow" $kaUp1; $evUp1Rel = @($sim.events)
Assert-Sim "10g5a_Arrows_Tactic_Up1" (($evUp1 -contains "alias:r14_tc_up_dn1") -and ($evUp1Rel -contains "alias:r14_tc_up_up1")) ($evUp1 -join ',' + '|' + ($evUp1Rel -join ','))
$sim.events.Clear(); $kaUp2 = Press-Key "uparrow"; $evUp2 = @($sim.events)
$sim.events.Clear(); Release-Key "uparrow" $kaUp2; $evUp2Rel = @($sim.events)
Assert-Sim "10g5b_Arrows_Tactic_Up2" (($evUp2 -contains "alias:r14_tc_up_dn2") -and ($evUp2Rel -contains "alias:r14_tc_up_up2")) ($evUp2 -join ',' + '|' + ($evUp2Rel -join ','))
$sim.events.Clear(); $kaDn = Press-Key "downarrow"; $evDn = @($sim.events); $sim.events.Clear(); Release-Key "downarrow" $kaDn; $evDnRel = @($sim.events)
Assert-Sim "10g5c_Arrows_Tactic_Down" (($evDn -contains "alias:r14_tc_dn_dn") -and ($evDnRel -contains "alias:r14_tc_dn_up")) ($evDn -join ',')
$sim.events.Clear(); $kaRg = Press-Key "rightarrow"; $evRg = @($sim.events); $sim.events.Clear(); Release-Key "rightarrow" $kaRg; $evRgRel = @($sim.events)
Assert-Sim "10g5d_Arrows_Tactic_Right" (($evRg -contains "alias:r14_tc_rg_dn") -and ($evRgRel -contains "alias:r14_tc_rg_up")) ($evRg -join ',')
$sim.events.Clear(); $kaLf = Press-Key "leftarrow"; $evLf = @($sim.events); $sim.events.Clear(); Release-Key "leftarrow" $kaLf; $evLfRel = @($sim.events)
Assert-Sim "10g5e_Arrows_Tactic_Left" (($evLf -contains "alias:r14_tc_lf_dn") -and ($evLfRel -contains "alias:r14_tc_lf_up")) ($evLf -join ',')

$krc = Press-Key "rctrl"; Release-Key "rctrl" $krc
$sim.events.Clear(); $kaHL = Press-Key "leftarrow"; $evHL = @($sim.events); Release-Key "leftarrow" $kaHL
$sim.events.Clear(); $kaHR = Press-Key "rightarrow"; $evHR = @($sim.events); Release-Key "rightarrow" $kaHR
$sim.events.Clear(); $kaHD = Press-Key "downarrow"; $evHD = @($sim.events); Release-Key "downarrow" $kaHD
Assert-Sim "10g6a_Arrows_BuySolo_NT_GJ_SRY" (($evHL -contains "alias:r14_buy_lf_solo") -and ($evHR -contains "alias:r14_buy_rg_solo") -and ($evHD -contains "alias:r14_buy_dn_solo")) ($evHL -join ',')
$kaUpH = Press-Key "uparrow"
$sim.events.Clear(); $kaUpL = Press-Key "leftarrow"; $evUpL = @($sim.events); Release-Key "leftarrow" $kaUpL
$sim.events.Clear(); $kaUpD = Press-Key "downarrow"; $evUpD = @($sim.events); Release-Key "downarrow" $kaUpD
$sim.events.Clear(); $kaUpR = Press-Key "rightarrow"; $evUpR = @($sim.events); Release-Key "rightarrow" $kaUpR
$sim.events.Clear(); Release-Key "uparrow" $kaUpH; $evUpHRel = @($sim.events)
Assert-Sim "10g6b_Arrows_UpCombo_Hype_NoHeart" (($evUpL -contains "alias:r14_hy_lf") -and ($evUpD -contains "alias:r14_hy_dn") -and ($evUpR -contains "alias:r14_hy_rg") -and ($evUpHRel -notcontains "alias:+ez")) ($evUpL -join ',')
$krc2 = Press-Key "rctrl"; Release-Key "rctrl" $krc2
Assert-Sim "10g6c_Turn180_LineupCH_Bound" (($sim.binds['mouse4'] -eq '+r14_m4_180') -and ($sim.binds['u'] -eq 'r14_lineup_ch_toggle')) "m4=$($sim.binds['mouse4']) u=$($sim.binds['u'])"

$keQ = Press-Key "e"; $kqE = Press-Key "q"; $sim.events.Clear(); Release-Key "e" $keQ; $evEQrel = @($sim.events); Release-Key "q" $kqE
Assert-Sim "06e_E_release_while_Q_no_lookoff" (-not ($evEQrel -contains "-lookatweapon")) ($evEQrel -join ",")
$sim.events.Clear(); Exec-CfgCmd "rdygo"; $evRdySlots = @($sim.events | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "10g7_rdygo_decoy_smoke_knife" (($evRdySlots -join ',') -eq 'slot3,slot8,slot9') ($evRdySlots -join ",")
Assert-Sim "00e_StartCrosshair_DynamicCircle_HalfShadow" ($sim.cvars['cl_crosshairstyle'] -eq '1' -and $sim.cvars['cl_crosshair_drawoutline'] -eq '2' -and $sim.cvars['cl_crosshairoutline_r'] -eq '255' -and $sim.cvars['cl_crosshairoutline_a'] -eq '128') "style=$($sim.cvars['cl_crosshairstyle']) out=$($sim.cvars['cl_crosshair_drawoutline']) a=$($sim.cvars['cl_crosshairoutline_a'])"

$sim.events.Clear()
$kalt = Press-Key "alt"
Assert-Sim "10d_ALT_donate_buymenu" (($sim.events -contains "buymenu") -and ($sim.cvars['cl_buywheel_donate_key'] -eq "1")) ($sim.events -join ",")
$sim.events.Clear()
Release-Key "alt" $kalt
Assert-Sim "10d_ALT_release_close" (@($sim.events) -contains "gameui_hide") (@($sim.events) -join ",")

$sim.events.Clear()
$kins = Press-Key "ins"
Assert-Sim "10e_INS_open_console" (@($sim.events) -contains "showconsole") (@($sim.events) -join ",")
$sim.events.Clear()
Release-Key "ins" $kins
Assert-Sim "10e_INS_release_refresh_hide" ((@($sim.events) -contains "hideconsole") -and ($sim.events[-1] -eq "hideconsole")) (@($sim.events) -join ",")

# 10h..10k: Gold Baseline Guarantees (#6 CTRL +duck, #7 ATTAX Boot, #8 Std-CH Cyan, #9 HUD Weiss nach SPACE+Q)
Assert-Sim "10h_CTRL_scancode224_native_duck" (($sim.binds['ctrl'] -eq '+duck') -and ($sim.binds['scancode224'] -eq '+duck')) "ctrl=$($sim.binds['ctrl']) sc224=$($sim.binds['scancode224'])"
Assert-Sim "10i_ATTAX_active_on_boot" ($sim.aliases['cm_agate'] -eq 'cm_atk') "cm_agate=$($sim.aliases['cm_agate'])"
$sim.events.Clear(); Exec-CfgCmd "cross0815"; Exec-CfgCmd "cm_nc4"
Assert-Sim "10j_Std_Crosshair_color_cyan_RGB" (($sim.cvars['cl_crosshaircolor'] -eq '5') -and ($sim.cvars['cl_crosshaircolor_r'] -eq '0') -and ($sim.cvars['cl_crosshaircolor_g'] -eq '255') -and ($sim.cvars['cl_crosshaircolor_b'] -eq '255')) "col=$($sim.cvars['cl_crosshaircolor']) rgb=$($sim.cvars['cl_crosshaircolor_r']),$($sim.cvars['cl_crosshaircolor_g']),$($sim.cvars['cl_crosshaircolor_b'])"
$ksp10k = Press-Key "space"; $kq10k = Press-Key "q"; Release-Key "space" $ksp10k; Release-Key "q" $kq10k
$hudOrder1 = $sim.cvars['cl_hud_color']
$kq10k2 = Press-Key "q"; $ksp10k2 = Press-Key "space"; Release-Key "q" $kq10k2; Release-Key "space" $ksp10k2
$hudOrder2 = $sim.cvars['cl_hud_color']
Assert-Sim "10k_HUD_white_after_SPACE_Q" (($hudOrder1 -eq '2') -and ($hudOrder2 -eq '2')) "hud1=$hudOrder1 hud2=$hudOrder2"

# 10l (v1.33.7.010): F1 & F2 UNBIND fuer CS2 Voting | Notes-Mirror auf PAUSE & ALT+PAUSE | F12/ROLLEN Tablet Live-Sync!
Assert-Sim "10l_F1_F2_unbound_and_PAUSE_bound" ((-not $sim.binds.ContainsKey('f1')) -and (-not $sim.binds.ContainsKey('f2')) -and (-not $sim.binds.ContainsKey('scancode58')) -and (-not $sim.binds.ContainsKey('scancode59')) -and ($sim.binds['pause'] -eq 'r14_f2_cur') -and ($sim.binds['scancode72'] -eq 'r14_f2_cur')) "f1=$($sim.binds['f1']) f2=$($sim.binds['f2']) pause=$($sim.binds['pause'])"
$sim.events.Clear(); $kpau = Press-Key "pause"; Release-Key "pause" $kpau
Assert-Sim "10l_PAUSE_opens_notes_console" ((@($sim.events) -contains "alias:notes") -and (@($sim.events) -contains "showconsole")) (@($sim.events) -join ",")
$sim.events.Clear(); $kalt10l = Press-Key "alt"; $kpaualt = Press-Key "pause"; Release-Key "pause" $kpaualt; Release-Key "alt" $kalt10l
Assert-Sim "10l_ALTPAUSE_reloads_and_restores_notes" ((@($sim.events) -contains "alias:notes_reload") -and ($sim.aliases['r14_f2_cur'] -eq 'r14_f2_notes')) "cur=$($sim.aliases['r14_f2_cur']) ev=$(@($sim.events) -join ',')"
$sim.events.Clear(); $kf12s = Press-Key "f12"; Release-Key "f12" $kf12s
Assert-Sim "10m_F12_runs_tablet_live_sync" ((@($sim.events) -contains "alias:r14_tablet_sync") -and ((@($sim.events) -join ',') -match 'TABLET LIVE-SYNC ANGEWENDET')) (@($sim.events) -join ",")
$kq10n = Press-Key "q"; $km10n = Press-Key "mouse1"; Release-Key "mouse1" $km10n
$hudAfterM1 = $sim.cvars['cl_hud_color']
$ksp10n = Press-Key "space"; Release-Key "q" $kq10n
$hudAfterQ = $sim.cvars['cl_hud_color']
Release-Key "space" $ksp10n
Assert-Sim "10n_3bit_HUD_red_until_all_released" (($hudAfterM1 -eq '6') -and ($hudAfterQ -eq '6') -and ($sim.cvars['cl_hud_color'] -eq '2')) "afterM1=$hudAfterM1 afterQ=$hudAfterQ afterAll=$($sim.cvars['cl_hud_color'])"

# 11. VOLL-TASTEN-SWEEP: jede gebundene Taste 2x druecken/loslassen (+ ALT-Kombis) -> unbekannte eigene Aliase sammeln
$sweepKeys = @($sim.binds.Keys | Where-Object { $_ -notin @('ins','scancode73') } | Sort-Object)
foreach ($pass in 1..2) {
  foreach ($k in $sweepKeys) {
    try { $d = Press-Key $k; Release-Key $k $d } catch { $simFailures.Add("11_sweep_${k}: $($_.Exception.Message)") }
  }
}
if ($sim.binds.ContainsKey('alt')) {
  foreach ($k in @('i','h','k','b','v','q','e','shift','g','y','x','c','f','pause')) {
    if (-not $sim.binds.ContainsKey($k)) { continue }
    try { $da = Press-Key 'alt'; $d = Press-Key $k; Release-Key $k $d; Release-Key 'alt' $da } catch { $simFailures.Add("11_sweep_alt_${k}: $($_.Exception.Message)") }
  }
}
$unknownList = @($script:unknownRuntime.Keys | Sort-Object)
foreach ($u in $unknownList) { $simFailures.Add("11_unknown_runtime_alias: $u") }

$res = [ordered]@{
  filesChecked   = $files.Count
  sweepKeys      = $sweepKeys.Count
  bomFiles       = $bomFiles.Count
  oversizedFiles = $oversizedFiles.Count
  logBugLines    = $logBugLines.Count
  longAliases    = $longAliases.Count
  cheatConvars   = $cheatConvars.Count
  runtimeBinds   = $runtimeBinds.Count
  missingInfo    = $brokenInfo.Count
  orphanPlus     = $orphanPlus.Count
  missingReqs    = $missingReqs.Count
  forbidden      = $forbiddenMatches.Count
  simFailures    = $simFailures.Count
  simPassed      = ($simFailures.Count -eq 0)
  passed         = ($bomFiles.Count -eq 0 -and $oversizedFiles.Count -eq 0 -and $logBugLines.Count -eq 0 -and $longAliases.Count -eq 0 -and $cheatConvars.Count -eq 0 -and $runtimeBinds.Count -eq 0 -and $brokenInfo.Count -eq 0 -and $orphanPlus.Count -eq 0 -and $missingReqs.Count -eq 0 -and $forbiddenMatches.Count -eq 0 -and $simFailures.Count -eq 0)
  details        = [ordered]@{
    bomFiles       = $bomFiles
    oversizedFiles = $oversizedFiles
    logBugLines    = $logBugLines
    longAliases    = $longAliases
    cheatConvars   = $cheatConvars
    runtimeBinds   = $runtimeBinds
    brokenInfo     = $brokenInfo
    orphanPlus     = $orphanPlus
    missingReqs    = $missingReqs
    forbidden      = $forbiddenMatches
    simFailures    = $simFailures
  }
}
$res | ConvertTo-Json -Depth 5
if (-not $res.passed) { exit 1 }
