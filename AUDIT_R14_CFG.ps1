# ==============================================================================
# LEETED(TM) R14 PRO - DEEP AUDIT (Bugs, Dead Code, Overrides, //#info Abdeckung)
# Read-only: aendert KEINE Datei. Gibt JSON-Report aus.
# ==============================================================================
param([string]$CfgRoot = "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg")
$ErrorActionPreference = "Stop"

# Exec-Reihenfolge wie im Spiel (valve.rc -> R14.cfg -> core -> FIXED_INPUT)
$files = @(
  Get-Item "$CfgRoot\valve.rc"
  Get-ChildItem "$CfgRoot\leeted\*.cfg"
  Get-ChildItem "$CfgRoot\leeted\core\*.cfg"
  Get-ChildItem "$CfgRoot\user\*.cfg"
)

$aliasDefs  = @{}   # name -> list of "file:line"
$aliasBody  = @{}   # name -> last body
$aliasBodies= @{}   # name -> set of distinct bodies
$bindDefs   = @{}   # key -> list of "file:line => cmd"
$refs       = @{}   # token -> list of "file:line"
$missingInfo= [System.Collections.Generic.List[string]]::new()
$infoPerFile= [ordered]@{}

function Split-Stmts([string]$s) {
  $out = @(); $sb = ""; $q = $false
  foreach ($ch in $s.ToCharArray()) {
    if ($ch -eq '"') { $q = -not $q; $sb += $ch }
    elseif ($ch -eq ';' -and -not $q) { if ($sb.Trim()) { $out += $sb.Trim() }; $sb = "" }
    else { $sb += $ch }
  }
  if ($sb.Trim()) { $out += $sb.Trim() }
  return $out
}
function Add-Ref([string]$tok, [string]$loc) {
  if (-not $tok) { return }
  $k = $tok.ToLower()
  if (-not $refs.ContainsKey($k)) { $refs[$k] = [System.Collections.Generic.List[string]]::new() }
  $refs[$k].Add($loc)
}
function Collect-Refs([string]$body, [string]$loc) {
  foreach ($st in (Split-Stmts $body)) {
    $toks = $st -split '\s+'
    $head = $toks[0].Trim('"')
    if ($head -eq 'alias' -and $toks.Count -ge 3) {
      Add-Ref ($toks[2].Trim('"')) $loc      # alias X Y  -> Y wird referenziert
    } elseif ($head -eq 'bind' -and $toks.Count -ge 3) {
      Add-Ref ($toks[2].Trim('"')) $loc
    } else {
      Add-Ref $head $loc
    }
  }
}

foreach ($f in $files) {
  $lines = Get-Content $f.FullName -Encoding UTF8
  $stmtCount = 0; $infoCount = 0
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $t = $lines[$i].Trim()
    if (-not $t -or $t.StartsWith('//')) { continue }
    $stmtCount++
    $loc = "$($f.Name):$($i+1)"
    $prev = if ($i -gt 0) { $lines[$i-1].Trim() } else { "" }
    if ($prev -match '^//#info') { $infoCount++ } else { $missingInfo.Add("$loc -> $($t.Substring(0,[Math]::Min(90,$t.Length)))") }

    if ($t -match '^alias\s+"?([^"\s]+)"?\s+"(.*)"\s*$' -or $t -match '^alias\s+"?([^"\s]+)"?\s+(\S+)\s*$') {
      $n = $Matches[1].ToLower(); $b = $Matches[2]
      if (-not $aliasDefs.ContainsKey($n)) { $aliasDefs[$n] = [System.Collections.Generic.List[string]]::new(); $aliasBodies[$n] = @{} }
      $aliasDefs[$n].Add($loc); $aliasBody[$n] = $b; $aliasBodies[$n][$b] = $loc
      Collect-Refs $b $loc
    } elseif ($t -match '^bind\s+"?([^"\s]+)"?\s+"(.*)"\s*$' -or $t -match '^bind\s+"?([^"\s]+)"?\s+(\S+)\s*$') {
      $k = $Matches[1].ToLower(); $c = $Matches[2]
      if (-not $bindDefs.ContainsKey($k)) { $bindDefs[$k] = [System.Collections.Generic.List[string]]::new() }
      $bindDefs[$k].Add("$loc => $c")
      Collect-Refs $c $loc
    } else {
      Collect-Refs $t $loc
    }
  }
  $infoPerFile[$f.Name] = "$infoCount/$stmtCount"
}

# Nested alias definitions inside bodies (alias X Y) also define X
foreach ($n in @($aliasBody.Keys)) {
  foreach ($st in (Split-Stmts $aliasBody[$n])) {
    if ($st -match '^alias\s+"?([^"\s]+)"?\s+') {
      $d = $Matches[1].ToLower()
      if (-not $aliasDefs.ContainsKey($d)) { $aliasDefs[$d] = [System.Collections.Generic.List[string]]::new(); $aliasBodies[$d] = @{} }
      $aliasDefs[$d].Add("(dyn in $n)")
    }
  }
}

# Custom-Prefix Tokens, die kein Engine-Befehl sein koennen
$customRx = '^[+-]?(r1\d_|r\d_|bm_|hh_|sp_s|sp_sens|act_|q_|opt_|quick_|best_|look\d|av_|hud_|cross_|color_|sens|jump_check|buy_|use_buy|item_cancel|noop|space_|qy|tknife|mw|nade|dropbomb|donate|clutch|hand>|<hand|r14|r13|r12|r11|r10)'
$undefined = @()
foreach ($tok in $refs.Keys) {
  if ($tok -match $customRx -and -not $aliasDefs.ContainsKey($tok)) {
    $undefined += "$tok  <- $($refs[$tok][0]) (x$($refs[$tok].Count))"
  }
}

# +X ohne -X (Taste wuerde haengen) — global inkl. dyn. Definitionen
$orphan = @()
foreach ($n in $aliasDefs.Keys) {
  if ($n.StartsWith('+') -and -not $aliasDefs.ContainsKey('-' + $n.Substring(1))) { $orphan += $n }
}

# Dead aliases: definiert, nie referenziert, kein opt_/+/-/Konsolen-Befehl
$consoleApi = '^(opt_|info_|#|menu$|fix$|r11_rescue$|.*_help$|sensmode|hudcol$|proview$)'
$dead = @()
foreach ($n in $aliasDefs.Keys) {
  if (-not $refs.ContainsKey($n) -and $n -notmatch '^[+-]' -and $n -notmatch $consoleApi) { $dead += $n }
}

# Mehrfach-Definition mit UNTERSCHIEDLICHEM Body auf Top-Level (Override-Kette)
$overrides = @()
foreach ($n in $aliasBodies.Keys) {
  $tops = @($aliasDefs[$n] | Where-Object { $_ -notmatch '^\(dyn' })
  if ($tops.Count -gt 1 -and $aliasBodies[$n].Count -gt 1) { $overrides += "$n : $($tops -join ', ')" }
}

# Key mehrfach mit unterschiedlichem Command gebunden
$bindConflicts = @()
foreach ($k in $bindDefs.Keys) {
  $cmds = @($bindDefs[$k] | ForEach-Object { ($_ -split ' => ',2)[1] } | Select-Object -Unique)
  if ($cmds.Count -gt 1) { $bindConflicts += "$k : $($bindDefs[$k] -join ' | ')" }
}

# Long statements (> 255 Zeichen Body ist Source-2 Risiko, > 320 hart)
$long = @()
foreach ($f in $files) {
  $ln = 0
  foreach ($l in (Get-Content $f.FullName -Encoding UTF8)) { $ln++; if ($l.Trim().Length -gt 300 -and -not $l.Trim().StartsWith('//')) { $long += "$($f.Name):$ln len=$($l.Trim().Length)" } }
}

[ordered]@{
  files          = $files.Count
  aliases        = $aliasDefs.Count
  binds          = $bindDefs.Count
  undefinedRefs  = $undefined.Count
  orphanPlus     = $orphan.Count
  bindConflicts  = $bindConflicts.Count
  overrides      = $overrides.Count
  deadAliases    = $dead.Count
  missingInfo    = $missingInfo.Count
  longOver300    = $long.Count
  infoPerFile    = $infoPerFile
  details        = [ordered]@{
    undefinedRefs = $undefined | Sort-Object
    orphanPlus    = $orphan | Sort-Object
    bindConflicts = $bindConflicts | Sort-Object
    overrides     = $overrides | Sort-Object
    deadAliases   = $dead | Sort-Object
    longOver300   = $long
    missingInfoSample = @($missingInfo | Select-Object -First 60)
  }
} | ConvertTo-Json -Depth 5
