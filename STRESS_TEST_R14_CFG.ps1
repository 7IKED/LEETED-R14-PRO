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
  'cl_use_opens_buy_menu 1',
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
$insRaw = Get-Content "$CfgRoot\leeted\core\07_hud_faceit_ins.cfg" -Raw -Encoding UTF8
if ($insRaw -match 'alias\s+"?(\+|-)?r14_ins_refresh[^"\n]*"[^"\n]*\bscancode73\b') {
  $forbiddenMatches += '07_hud_faceit_ins.cfg rebinds scancode73 inside +r14_ins_refresh'
}
$buyRaw = Get-Content "$CfgRoot\leeted\core\08_buy_donate_economy.cfg" -Raw -Encoding UTF8
if ($buyRaw -notmatch 'alias\s+"?bm_open_reset"?\s+"[^"]*alias bm_open_main bm_main\b') {
  $missingReqs += '08_buy_donate_economy: bm_open_reset must restore alias bm_open_main bm_main'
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
$script:customAliasRx = '^[+-]?(r1\d_|bm_|hh_|sp_s|act_|q_|quick_|best_weapon|look\d|av_|hud_|cross_|color_|sens_|sensmode|jump_check|buy_|use_buy|qy|r14|r13|r12|r11|r10)'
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
Assert-Sim "00c_SingleAction_JumpDuck" (
  $sim.aliases['r14_jmp_silent_dn'] -eq '+jump' -and
  $sim.aliases['r14_jmp_silent_up'] -eq '-jump' -and
  $sim.aliases['r14_jmp_duck_dn']   -eq '+duck' -and
  $sim.aliases['r14_jmp_duck_up']   -eq '-duck'
) "silent=$($sim.aliases['r14_jmp_silent_dn']) duck=$($sim.aliases['r14_jmp_duck_dn'])"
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

# 3. SPACE + Q -> Messer
$sim.events.Clear()
$ksp = Press-Key "space"
$sim.events.Clear()
$kq = Press-Key "q"
$ev3 = @($sim.events)
$ev3Slots = @($ev3 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "03_SPACE_Q_knife" ($ev3Slots.Count -gt 0 -and $ev3Slots[-1] -eq "slot3") ($ev3 -join ",")
Release-Key "q" $kq
Release-Key "space" $ksp

# 4. SPACE + Q + E -> Handfeuerwaffe latched bis naechstes Q
$sim.events.Clear()
$ksp = Press-Key "space"
$kq = Press-Key "q"
$sim.events.Clear()
$ke = Press-Key "e"
$ev4 = @($sim.events)
$ev4Slots = @($ev4 | Where-Object { $_ -match '^slot\d+$' })
Assert-Sim "04_SPACE_Q_E_pistol_latch" ($ev4Slots.Count -gt 0 -and $ev4Slots[-1] -eq "slot2") ($ev4 -join ",")
$sim.events.Clear()
Release-Key "e" $ke
Release-Key "q" $kq
Release-Key "space" $ksp
$ev4rel = @($sim.events)
Assert-Sim "04_SPACE_Q_E_stays_on_release" (($ev4rel -notcontains "alias:best_weapon") -and ($ev4rel -notcontains "slot1") -and ($ev4rel -notcontains "slot3")) ($ev4rel -join ",")
$kq = Press-Key "q"; Release-Key "q" $kq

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

# 6. E stehend + B Buy-Open / Close & 2. Druck wieder Open
$sim.events.Clear()
$ke = Press-Key "e"
Assert-Sim "06_E_stand_buymenu" (@($sim.events) -contains "buymenu") (@($sim.events) -join ",")
$sim.events.Clear()
Release-Key "e" $ke
Assert-Sim "06_E_stand_buy_close" (@($sim.events) -contains "gameui_hide") (@($sim.events) -join ",")
$sim.events.Clear()
$ke2 = Press-Key "e"
Assert-Sim "06_E_stand_2nd_buymenu" (@($sim.events) -contains "buymenu") (@($sim.events) -join ",")
Release-Key "e" $ke2

$sim.events.Clear()
$kb = Press-Key "b"
Assert-Sim "06_B_buymenu_open" (@($sim.events) -contains "buymenu") (@($sim.events) -join ",")
$sim.events.Clear()
Release-Key "b" $kb
Assert-Sim "06_B_buymenu_close" (@($sim.events) -contains "gameui_hide") (@($sim.events) -join ",")

# 7. Taste N = Duckjump <-> Silent Jump + Konsole (ohne +jump)
$sim.events.Clear()
$kn = Press-Key "n"
$ev7a = @($sim.events)
Assert-Sim "07_N_1st_duck_console_nojump" (($ev7a -contains "showconsole") -and ($ev7a -notcontains "+jump") -and ($ev7a -contains "alias:r14_n_set_duck")) ($ev7a -join ",")
$sim.events.Clear()
Release-Key "n" $kn
Assert-Sim "07_N_1st_release_hideconsole" (@($sim.events) -contains "hideconsole") (@($sim.events) -join ",")
$sim.events.Clear()
$kn2 = Press-Key "n"
$ev7b = @($sim.events)
Assert-Sim "07_N_2nd_silent_console" (($ev7b -contains "showconsole") -and ($ev7b -contains "alias:r14_n_set_silent")) ($ev7b -join ",")
Release-Key "n" $kn2

# 8. B halten + SPACE = Rollen von B und SPACE tauschen live + wieder zurueck
$kb = Press-Key "b"
$sim.events.Clear()
$ksp = Press-Key "space"
Assert-Sim "08_B_SPACE_swap_1" (($sim.events -contains "showconsole") -and ($sim.aliases['r14_sb_swap_state'] -eq 'r14_sb_msg_swapped')) ($sim.events -join ",")
Release-Key "space" $ksp
$sim.events.Clear()
Release-Key "b" $kb
Assert-Sim "08_B_SPACE_swap_hide" (@($sim.events) -contains "hideconsole") (@($sim.events) -join ",")
# Nach Swap darf B kein buymenu oeffnen, sondern SPACE muss buymenu oeffnen
$sim.events.Clear(); $kbS = Press-Key "b"; $ev8b = @($sim.events); Release-Key "b" $kbS
Assert-Sim "08_AfterSwap_B_no_buymenu" (-not ($ev8b -contains "buymenu")) ($ev8b -join ",")
$sim.events.Clear(); $kspS = Press-Key "space"; $ev8sp = @($sim.events); Release-Key "space" $kspS
Assert-Sim "08_AfterSwap_SPACE_buymenu" ($ev8sp -contains "buymenu") ($ev8sp -join ",")
# Ruecktausch
$kb = Press-Key "b"; $ksp = Press-Key "space"; Release-Key "space" $ksp; Release-Key "b" $kb
Assert-Sim "08_Swap_Restored" ($sim.aliases['r14_sb_swap_state'] -eq 'r14_sb_msg_normal') $sim.aliases['r14_sb_swap_state']

# 9. Historic Sneak-Latch: SPACE + 2x SHIFT rastet ein; SPACE + 1x SHIFT resettet
$ksp = Press-Key "space"
$ksh1 = Press-Key "shift"; Release-Key "shift" $ksh1
$sim.events.Clear()
$ksh2 = Press-Key "shift"
Assert-Sim "09_SPACE_2xSHIFT_latch" ($sim.events -contains "+sprint") ($sim.events -join ",")
Release-Key "shift" $ksh2
$sim.events.Clear()
Release-Key "space" $ksp
Assert-Sim "09_SPACE_2xSHIFT_stays_on_SPACE_up" (-not ($sim.events -contains "-sprint")) ($sim.events -join ",")
# While Sneak-Latch active, E must ONLY +use (door mode)
$sim.events.Clear()
$keSnk = Press-Key "e"; $ev5snk = @($sim.events); Release-Key "e" $keSnk
Assert-Sim "05c_E_with_sneak_latch_door_only" (($ev5snk -contains "+use") -and -not ($ev5snk -contains "buymenu")) ($ev5snk -join ",")
$sim.events.Clear()
$ksh3 = Press-Key "shift"; Release-Key "shift" $ksh3
Assert-Sim "09_Sneak_Latch_clears_on_next_SHIFT" ($sim.events -contains "-sprint") ($sim.events -join ",")

$ksp = Press-Key "space"
$ksh1 = Press-Key "shift"; Release-Key "shift" $ksh1
Release-Key "space" $ksp
$sim.events.Clear()
$kshNext = Press-Key "shift"; $ev9nextDn = @($sim.events); $sim.events.Clear(); Release-Key "shift" $kshNext
Assert-Sim "09_SPACE_1xSHIFT_spacekill" (($sim.aliases['r14_sneak_state'] -eq 'r14_sneak_msg_off') -and ($ev9nextDn -contains "+sprint") -and (@($sim.events) -contains "-sprint")) ("state=$($sim.aliases['r14_sneak_state']) up=$($sim.events -join ',')")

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
$kmwDn = Press-Key "mwheeldown"
Assert-Sim "10c_MWDown_jump" ($sim.events -contains "+jump") ($sim.events -join ",")
Release-Key "mwheeldown" $kmwDn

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

# 11. VOLL-TASTEN-SWEEP: jede gebundene Taste 2x druecken/loslassen (+ ALT-Kombis) -> unbekannte eigene Aliase sammeln
$sweepKeys = @($sim.binds.Keys | Where-Object { $_ -notin @('ins','scancode73') } | Sort-Object)
foreach ($pass in 1..2) {
  foreach ($k in $sweepKeys) {
    try { $d = Press-Key $k; Release-Key $k $d } catch { $simFailures.Add("11_sweep_${k}: $($_.Exception.Message)") }
  }
}
if ($sim.binds.ContainsKey('alt')) {
  foreach ($k in @('i','h','k','b','v','q','e','shift','g','y','x','c','f')) {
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
