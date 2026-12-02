# ==============================================================================
# LEETED™ R14 PRO — PER-STEAM-ACCOUNT GIT VAULT, TIME-MACHINE (◄ / ►),
# CRASH-SAFE STATE JOURNAL & SILENT GITHUB DEBUG TELEMETRY ENGINE
# Version: 1.33.007.77*_testphase-001[ALPHA] (Jan 2027) -> Release: 1.33.007.77*
# ==============================================================================
param(
  [ValidateSet("sync","prev","next","checkout","debug","status","save_state")][string]$Action = "status",
  [string]$CommitHash = "",
  [string]$AccountId = "52645",
  [string]$DebugNote = "",
  [string]$StateJson = ""
)
$ErrorActionPreference = "SilentlyContinue"
function Emit($o) { $o | ConvertTo-Json -Compress -Depth 6 | Write-Output }

$vaultRoot   = "C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS"
$stateFile   = Join-Path $vaultRoot "CRASH_SAFE_SESSION_STATE.json"
$steamDir    = "C:\Program Files (x86)\Steam"
$userdataDir = Join-Path $steamDir "userdata"
$csgoCfgDir  = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
$leetedReg   = "HKCU:\Software\LEETED\Netcode"

New-Item -ItemType Directory -Path $vaultRoot -Force | Out-Null
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }

# ------------------------------------------------------------------------------
# 1. CRASH-SAFE SESSION JOURNAL (MERKT SICH ALLES SOFORT AUF DISK + REGISTRY:
#    WAS WAR · WAS GRADE IST · WAS MUSS · NÄCHSTE SCHRITTE)
# ------------------------------------------------------------------------------
function Get-CrashSafeState {
  $reg = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
  $defaultState = [ordered]@{
    version       = "1.33.007.77*_testphase-001[ALPHA] (Jan 2027)"
    targetRelease = "1.33.007.77*"
    timestamp     = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    activeSteamId = "52645"
    personaName   = "𝕭𝖎𝖌𝖒𝖆иツ"
    steamId64     = "76561197960318373"
    rate          = $(if ($reg.RatePreset) { $reg.RatePreset } else { "LOW" })
    ttl           = $(if ($reg.CustomTTL) { [int]$reg.CustomTTL } else { 58 })
    mtu           = $(if ($reg.TargetMtu) { [int]$reg.TargetMtu } else { 1460 })
    calibAdapter  = $(if ($reg.CalibAdapter) { $reg.CalibAdapter } else { "AUTO" })
    threads       = $(if ($reg.LaunchThreads) { [int]$reg.LaunchThreads } else { 12 })
    pinned        = $(if ($null -ne $reg.Pinned) { [int]$reg.Pinned -eq 1 } else { $true })
    launchOptions = $(if ($reg.LockedLaunchOptions) { $reg.LockedLaunchOptions } else { "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" })
    resolution    = $(if ($reg.LockedResolution) { $reg.LockedResolution } else { "1280x960" })
    displayMode   = $(if ($reg.LockedDisplayMode) { $reg.LockedDisplayMode } else { "FULL" })
    videoPreset   = $(if ($reg.LockedVideoPreset) { $reg.LockedVideoPreset } else { "STD" })
    playerContrast= $(if ($null -ne $reg.PlayerContrast) { [int]$reg.PlayerContrast } else { 0 })
    customProfile = $(if ($reg.ActiveCustomProfile) { $reg.ActiveCustomProfile } else { "PRO_STD" })
    customChecks  = $(if ($reg.CustomSelectedChecks) { $reg.CustomSelectedChecks } else { "mtu_ttl,cs2rate,netstack,tcp_ports,cplmouse,power,park,usb,hib,hags,msi,nv_lowlat,gpuprio,dvr,gamemode,sysresp,cs2prio,svctrim,bgapps,vfx,wupause,hpet,r14_zerobind,r14_lowlatsleep,r14_vidpreset,lte_qos" })
    debugSilent   = $(if ($null -ne $reg.SilentDebugOn) { [int]$reg.SilentDebugOn -eq 1 } else { $true })
    journal       = [ordered]@{
      wasWar    = "R14 PRO (1.33.007.77*_testphase-001[ALPHA]) geladen · Ende-R12 Crosshair & Zero-Bind aktiv"
      wasIst    = "100% Pro-Zustand · Rate LOW 98304 · Video STANDARD (1280x960) · Mouse 1:1 SPI=[0,0,0]"
      wasMuss   = "Watchdog & Silent-Git-Snapshot halten Einstellungen auch bei Stromausfall/Reboot synchron"
      schritte  = "1. Auto-Resume aus Crash-Journal -> 2. Git-Vault Sync (Account 52645) -> 3. CS2 Ready"
    }
  }
  if (Test-Path $stateFile) {
    try {
      $loaded = Get-Content $stateFile -Raw -Encoding UTF8 | ConvertFrom-Json
      if ($loaded) {
        foreach ($k in @("rate","ttl","mtu","calibAdapter","threads","pinned","launchOptions","resolution","displayMode","videoPreset","playerContrast","customProfile","customChecks","debugSilent")) {
          if ($null -ne $loaded.$k) { $defaultState[$k] = $loaded.$k }
        }
        if ($loaded.journal) {
          $defaultState.journal.wasWar   = $loaded.journal.wasWar
          $defaultState.journal.wasIst   = $loaded.journal.wasIst
          $defaultState.journal.wasMuss  = $loaded.journal.wasMuss
          $defaultState.journal.schritte = $loaded.journal.schritte
        }
      }
    } catch {}
  }
  return $defaultState
}

function Save-CrashSafeState($st) {
  $st.timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
  Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $st.rate -Force
  Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value ([int]$st.ttl) -Type DWord -Force
  if ($st.mtu) { Set-ItemProperty -Path $leetedReg -Name "TargetMtu" -Value ([int]$st.mtu) -Type DWord -Force }
  if ($st.calibAdapter) { Set-ItemProperty -Path $leetedReg -Name "CalibAdapter" -Value ([string]$st.calibAdapter) -Force }
  Set-ItemProperty -Path $leetedReg -Name "LaunchThreads" -Value ([int]$st.threads) -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "Pinned" -Value $(if ($st.pinned) { 1 } else { 0 }) -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $st.launchOptions -Force
  Set-ItemProperty -Path $leetedReg -Name "LockedResolution" -Value $st.resolution -Force
  Set-ItemProperty -Path $leetedReg -Name "LockedDisplayMode" -Value $st.displayMode -Force
  Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value $st.videoPreset -Force
  if ($null -ne $st.playerContrast) { Set-ItemProperty -Path $leetedReg -Name "PlayerContrast" -Value ([int]$st.playerContrast) -Type DWord -Force }
  Set-ItemProperty -Path $leetedReg -Name "ActiveCustomProfile" -Value $st.customProfile -Force
  Set-ItemProperty -Path $leetedReg -Name "CustomSelectedChecks" -Value $st.customChecks -Force
  Set-ItemProperty -Path $leetedReg -Name "SilentDebugOn" -Value $(if ($st.debugSilent) { 1 } else { 0 }) -Type DWord -Force
  ($st | ConvertTo-Json -Depth 6) | Set-Content -Path $stateFile -Encoding UTF8 -Force
}

$curState = Get-CrashSafeState
if ($Action -eq "save_state" -and $StateJson) {
  try {
    $incoming = $StateJson | ConvertFrom-Json
    foreach ($p in $incoming.PSObject.Properties) {
      if ($p.Name -eq "journal") {
        foreach ($jp in $p.Value.PSObject.Properties) { $curState.journal[$jp.Name] = $jp.Value }
      } else {
        $curState[$p.Name] = $p.Value
      }
    }
    Save-CrashSafeState $curState
  } catch {}
}

# ------------------------------------------------------------------------------
# 2. PER-STEAM-ACCOUNT GIT VAULT & PORTABLE SESSION PACK (ALL ACCOUNTS IN USERDATA)
# ------------------------------------------------------------------------------
$loginUsersPath = Join-Path $steamDir "config\loginusers.vdf"
$steamConfigPath= Join-Path $steamDir "config\config.vdf"
$accounts = @()

if (Test-Path $userdataDir) {
  Get-ChildItem $userdataDir -Directory | Where-Object { $_.Name -match '^[0-9]+$' -and $_.Name -ne '0' } | ForEach-Object {
    $accId = $_.Name
    $accVault = Join-Path $vaultRoot "steam_acc_$accId"
    New-Item -ItemType Directory -Path "$accVault\cs2_local_cfg" -Force | Out-Null
    New-Item -ItemType Directory -Path "$accVault\csgo_cfg\leeted" -Force | Out-Null
    New-Item -ItemType Directory -Path "$accVault\csgo_cfg\user\moddleview" -Force | Out-Null
    New-Item -ItemType Directory -Path "$accVault\steam_session_auth" -Force | Out-Null
    New-Item -ItemType Directory -Path "$accVault\debug_telemetry" -Force | Out-Null

    if (-not (Test-Path "$accVault\.git")) {
      Push-Location $accVault
      git init | Out-Null
      git branch -M main | Out-Null
      Pop-Location
    }
    $accounts += [pscustomobject]@{ Id = $accId; Vault = $accVault; Userdata = $_.FullName }
  }
}

$targetAcc = $accounts | Where-Object { $_.Id -eq $AccountId } | Select-Object -First 1
if (-not $targetAcc -and $accounts.Count -gt 0) { $targetAcc = $accounts[0] }
$vDir = if ($targetAcc) { $targetAcc.Vault } else { Join-Path $vaultRoot "steam_acc_52645" }

function Sync-AccountVaultAndPack($acc, [string]$commitMsg = "") {
  $vd = $acc.Vault
  $ud = $acc.Userdata
  # 1. Copy CS2 730 local cfg & localconfig.vdf
  if (Test-Path "$ud\730\local\cfg") {
    Copy-Item "$ud\730\local\cfg\*" "$vd\cs2_local_cfg\" -Recurse -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path "$ud\config\localconfig.vdf") {
    Copy-Item "$ud\config\localconfig.vdf" "$vd\steam_session_auth\localconfig.vdf" -Force -ErrorAction SilentlyContinue
  }
  # 2. Copy Steam Login Session Tokens / AutoLogin / Cookies metadata for portable instant restore
  if (Test-Path $loginUsersPath) {
    Copy-Item $loginUsersPath "$vd\steam_session_auth\loginusers.vdf" -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path $steamConfigPath) {
    Copy-Item $steamConfigPath "$vd\steam_session_auth\config.vdf" -Force -ErrorAction SilentlyContinue
  }
  # 3. Copy R14 CS2 configs (valve.rc, autoexec.cfg, leeted/*.cfg, user/*.cfg)
  if (Test-Path $csgoCfgDir) {
    Copy-Item "$csgoCfgDir\valve.rc" "$vd\csgo_cfg\valve.rc" -Force -ErrorAction SilentlyContinue
    Copy-Item "$csgoCfgDir\autoexec.cfg" "$vd\csgo_cfg\autoexec.cfg" -Force -ErrorAction SilentlyContinue
    Copy-Item "$csgoCfgDir\leeted\*.cfg" "$vd\csgo_cfg\leeted\" -Force -ErrorAction SilentlyContinue
    Copy-Item "$csgoCfgDir\user\*.cfg" "$vd\csgo_cfg\user\" -Force -ErrorAction SilentlyContinue
    Copy-Item "$csgoCfgDir\user\moddleview\*.cfg" "$vd\csgo_cfg\user\moddleview\" -Force -ErrorAction SilentlyContinue
  }
  # 4. Save Crash-Safe Session State inside the account vault + 1-Click Portable Restore Script
  Save-CrashSafeState $curState
  Copy-Item $stateFile "$vd\CRASH_SAFE_SESSION_STATE.json" -Force -ErrorAction SilentlyContinue

  $restoreScript = @"
# LEETED R14 PRO — 1-CLICK PORTABLE ACCOUNT & SESSION RESTORE (Account $($acc.Id))
`$ErrorActionPreference = 'SilentlyContinue'
`$here = Split-Path -Parent `$MyInvocation.MyCommand.Path
Copy-Item "`$here\cs2_local_cfg\*" "C:\Program Files (x86)\Steam\userdata\$($acc.Id)\730\local\cfg\" -Recurse -Force
Copy-Item "`$here\steam_session_auth\localconfig.vdf" "C:\Program Files (x86)\Steam\userdata\$($acc.Id)\config\localconfig.vdf" -Force
Copy-Item "`$here\steam_session_auth\loginusers.vdf" "C:\Program Files (x86)\Steam\config\loginusers.vdf" -Force
Copy-Item "`$here\csgo_cfg\*" "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\" -Recurse -Force
Write-Host "[OK] Account $($acc.Id) (𝕭𝖎𝖌𝖒𝖆иツ) Session, AutoLogin, Video & R14 PRO Configs 100% wiederhergestellt!" -ForegroundColor Green
"@
  Set-Content "$vd\RESTORE_ACCOUNT_ANYWHERE.ps1" $restoreScript -Encoding UTF8 -Force

  # 5. Commit snapshot in account Git repo
  Push-Location $vd
  git add -A | Out-Null
  $msg = if ($commitMsg) { $commitMsg } else { "snap(acc-$($acc.Id)): R14 1.33.007.77* [$($curState.customProfile) | Rate $($curState.rate) | Video $($curState.videoPreset)]" }
  git commit -m $msg | Out-Null
  Pop-Location

  # 6. Export Portable Account Pack ZIP
  $packZip = Join-Path $vaultRoot "LEETED_ACCOUNT_$($acc.Id)_PORTABLE_PACK.zip"
  if (Test-Path $packZip) { Remove-Item $packZip -Force -ErrorAction SilentlyContinue }
  Compress-Archive -Path "$vd\cs2_local_cfg","$vd\csgo_cfg","$vd\steam_session_auth","$vd\CRASH_SAFE_SESSION_STATE.json","$vd\RESTORE_ACCOUNT_ANYWHERE.ps1" -DestinationPath $packZip -Force -ErrorAction SilentlyContinue
}

function Apply-VaultToLive($acc) {
  $vd = $acc.Vault
  $ud = $acc.Userdata
  if (Test-Path "$vd\cs2_local_cfg") {
    Copy-Item "$vd\cs2_local_cfg\*" "$ud\730\local\cfg\" -Recurse -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path "$vd\csgo_cfg\valve.rc") {
    Copy-Item "$vd\csgo_cfg\valve.rc" "$csgoCfgDir\valve.rc" -Force -ErrorAction SilentlyContinue
    Copy-Item "$vd\csgo_cfg\autoexec.cfg" "$csgoCfgDir\autoexec.cfg" -Force -ErrorAction SilentlyContinue
    Copy-Item "$vd\csgo_cfg\leeted\*.cfg" "$csgoCfgDir\leeted\" -Force -ErrorAction SilentlyContinue
    Copy-Item "$vd\csgo_cfg\user\*.cfg" "$csgoCfgDir\user\" -Force -ErrorAction SilentlyContinue
    Copy-Item "$vd\csgo_cfg\user\moddleview\*.cfg" "$csgoCfgDir\user\moddleview\" -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path "$vd\CRASH_SAFE_SESSION_STATE.json") {
    Copy-Item "$vd\CRASH_SAFE_SESSION_STATE.json" $stateFile -Force -ErrorAction SilentlyContinue
    $script:curState = Get-CrashSafeState
    Save-CrashSafeState $script:curState
  }
}

# ------------------------------------------------------------------------------
# 3. GIT TIME-MACHINE (◄ VORHERIGE VERSION / NÄCHSTE VERSION ► DURCHKLICKEN)
# ------------------------------------------------------------------------------
function Get-GitHistoryList($vd) {
  Push-Location $vd
  $headHash = (git rev-parse --short HEAD 2>$null).Trim()
  $logLines = @(git log main -n 25 --pretty=format:"%h|%ad|%s" --date=format:"%d.%m %H:%M" 2>$null)
  if (-not $logLines -or $logLines.Count -eq 0) {
    $logLines = @(git log -n 25 --pretty=format:"%h|%ad|%s" --date=format:"%d.%m %H:%M" 2>$null)
  }
  Pop-Location
  $items = @()
  $curIdx = 0
  for ($i = 0; $i -lt $logLines.Count; $i++) {
    $parts = $logLines[$i] -split '\|', 3
    if ($parts.Count -ge 3) {
      $h = $parts[0].Trim()
      $isHead = ($h -eq $headHash)
      if ($isHead) { $curIdx = $i }
      $items += [ordered]@{
        index   = $i
        hash    = $h
        date    = $parts[1].Trim()
        subject = $parts[2].Trim()
        current = $isHead
      }
    }
  }
  return [ordered]@{
    headHash = $headHash
    curIndex = $curIdx
    total    = $items.Count
    commits  = $items
  }
}

if ($Action -eq "sync") {
  foreach ($a in $accounts) {
    Sync-AccountVaultAndPack -acc $a -commitMsg $DebugNote
  }
}

if ($Action -in @("prev","next","checkout") -and $targetAcc) {
  $hist = Get-GitHistoryList $targetAcc.Vault
  $commits = $hist.commits
  if ($commits.Count -gt 0) {
    $targetHash = $CommitHash
    if ($Action -eq "prev") {
      # Older version in git log (index + 1)
      $nextIdx = [math]::Min($commits.Count - 1, $hist.curIndex + 1)
      $targetHash = $commits[$nextIdx].hash
    } elseif ($Action -eq "next") {
      # Newer version in git log (index - 1)
      $prevIdx = [math]::Max(0, $hist.curIndex - 1)
      $targetHash = $commits[$prevIdx].hash
    }
    if ($targetHash) {
      Push-Location $targetAcc.Vault
      git checkout $targetHash -- cs2_local_cfg csgo_cfg CRASH_SAFE_SESSION_STATE.json 2>$null
      git commit -m "timemachine(switch): rolled to version $targetHash" 2>$null | Out-Null
      Pop-Location
      Apply-VaultToLive $targetAcc
      $curState.journal.wasWar   = "Versionswechsel (Time-Machine) von $($hist.headHash)"
      $curState.journal.wasIst   = "Aktiv auf Git-Snapshot $targetHash (Account $($targetAcc.Id))"
      $curState.journal.schritte = "In CS2 mit 'exec valve.rc' oder 'fix' sofort aktiv"
      Save-CrashSafeState $curState
    }
  }
}

# ------------------------------------------------------------------------------
# 4. SILENT BACKGROUND DEBUG TELEMETRY -> DIRECT PUSH TO GITHUB (NO POPUPS!)
# ------------------------------------------------------------------------------
if ($Action -eq "debug" -and $targetAcc) {
  Sync-AccountVaultAndPack -acc $targetAcc -commitMsg "debug(telemetry): $($DebugNote -replace '\"','')"
  $diagObj = [ordered]@{
    timestamp     = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    version       = "1.33.007.77*_testphase-001[ALPHA] (Jan 2027)"
    targetRelease = "1.33.007.77*"
    account       = $targetAcc.Id
    persona       = $curState.personaName
    note          = $(if ($DebugNote) { $DebugNote } else { "Silent Auto-Debug Snapshot" })
    state         = $curState
    gitHistory    = (Get-GitHistoryList $targetAcc.Vault)
  }
  $diagJson = $diagObj | ConvertTo-Json -Depth 6
  Set-Content "$($targetAcc.Vault)\debug_telemetry\latest_debug.json" $diagJson -Encoding UTF8 -Force

  # Silent background commit & push to GitHub repo 7IKED/4poxxx (telemetry/latest_debug.json) without window or attention!
  $ghRepoDir = "C:\DEVKiTZ\01_PROJECTS\4poxxx"
  if (Test-Path "$ghRepoDir\.git") {
    New-Item -ItemType Directory -Path "$ghRepoDir\telemetry" -Force | Out-Null
    Set-Content "$ghRepoDir\telemetry\latest_debug.json" $diagJson -Encoding UTF8 -Force
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -WindowStyle Hidden -Command `"Set-Location '$ghRepoDir'; git add telemetry/latest_debug.json; git commit -m 'telemetry(silent-debug): auto-report $($diagObj.timestamp)'; git push origin main`"" -WindowStyle Hidden
  }
}

# Ensure initial snapshot exists if empty
if ($targetAcc) {
  $hCheck = Get-GitHistoryList $targetAcc.Vault
  if ($hCheck.total -eq 0) {
    Sync-AccountVaultAndPack -acc $targetAcc -commitMsg "init(acc-$($targetAcc.Id)): Initial R14 PRO 1.33.007.77*_testphase-001[ALPHA] Baseline"
  }
}

$finalHist = if ($targetAcc) { Get-GitHistoryList $targetAcc.Vault } else { @{ headHash="main"; curIndex=0; total=0; commits=@() } }
Emit @{
  type       = "vault_state"
  action     = $Action
  accountId  = $(if ($targetAcc) { $targetAcc.Id } else { "52645" })
  vaultPath  = $vDir
  packZip    = (Join-Path $vaultRoot "LEETED_ACCOUNT_52645_PORTABLE_PACK.zip")
  state      = $curState
  git        = $finalHist
  accounts   = @($accounts | ForEach-Object { @{ id=$_.Id; vault=$_.Vault } })
}
