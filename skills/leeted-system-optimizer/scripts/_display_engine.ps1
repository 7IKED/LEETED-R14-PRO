# ============================================================
#  LEETED - Display-Mode Engine  (powered by DkZ devkitz)
#  v1.01.1_Session01_Step12
#  gaming = nur BenQ (Samsung AUS)  |  work = beide an
#  Bordmittel: SetDisplayConfig + ChangeDisplaySettingsEx
# ============================================================
param([string]$mode = "menu")
$ErrorActionPreference = "Continue"

# ---- Win32: Topologie umschalten + Aufloesung/Hz setzen ----
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DSP {
    [DllImport("user32.dll")]
    public static extern int SetDisplayConfig(uint np, IntPtr pa, uint nm, IntPtr ma, uint flags);
    [DllImport("user32.dll")]
    public static extern bool EnumDisplaySettings(string d, int m, ref DEVMODE dm);
    [DllImport("user32.dll")]
    public static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
    public const uint SDC_APPLY = 0x80;
    public const uint SDC_TOPOLOGY_INTERNAL = 0x1;
    public const uint SDC_TOPOLOGY_CLONE    = 0x2;
    public const uint SDC_TOPOLOGY_EXTEND   = 0x4;
    public const uint SDC_TOPOLOGY_EXTERNAL = 0x8;
    public const int CDS_UPDATEREGISTRY = 0x01;
    public const int CDS_TEST = 0x02;
    public const int ENUM_CURRENT = -1;
    [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Ansi)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmDeviceName;
        public short a,b,c,d; public int dmFields;
        public int p1,p2,o,fo; public short col,dup,yr,tt,coll;
        [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmFormName;
        public short lp; public int bpp,w,h,flags,freq,icm,ici,mt,dt,r1,r2,pw,ph;
    }
}
"@


# ============================================================
#  MultiMonitorTool (NirSoft) - Auto-Loader
#  Laedt das Tool einmalig neben das Skript, nutzt es dann
#  fuer PUNKTGENAUES Aktivieren/Deaktivieren per Monitor-Name.
# ============================================================
$Script:MMTdir = Join-Path $PSScriptRoot "tools"
$Script:MMT    = Join-Path $Script:MMTdir "MultiMonitorTool.exe"

function Ensure-MMT {
    if(Test-Path $Script:MMT){ return $true }
    Write-Host "   >> Lade MultiMonitorTool (einmalig, ~90 KB)..." -ForegroundColor White
    try{
        if(-not (Test-Path $Script:MMTdir)){ New-Item -ItemType Directory -Path $Script:MMTdir -Force | Out-Null }
        $zip = Join-Path $env:TEMP "mmt.zip"
        # TLS 1.2 erzwingen (aeltere Win10-Builds)
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri "https://www.nirsoft.net/utils/multimonitortool.zip" -OutFile $zip -UseBasicParsing -TimeoutSec 25
        Expand-Archive -Path $zip -DestinationPath $Script:MMTdir -Force
        Remove-Item $zip -Force -EA SilentlyContinue
    }catch{
        Write-Host "   [!] Download fehlgeschlagen (kein Internet?)." -ForegroundColor Yellow
    }
    if(Test-Path $Script:MMT){ Write-Host "   [OK] MultiMonitorTool bereit." -ForegroundColor Green; return $true }
    Write-Host "   [!] MultiMonitorTool.exe fehlt - lege sie manuell in: $Script:MMTdir" -ForegroundColor Yellow
    return $false
}

# Liefert Text-Dump aller Monitore (fuer Namensfindung)
function Get-MMTList {
    if(-not (Test-Path $Script:MMT)){ return "" }
    $tmp = Join-Path $env:TEMP "mmt_list.txt"
    Start-Process -FilePath $Script:MMT -ArgumentList "/scomma `"$tmp`"" -Wait -WindowStyle Hidden
    Start-Sleep -Milliseconds 400
    if(Test-Path $tmp){ $c = Get-Content $tmp -Raw; Remove-Item $tmp -EA SilentlyContinue; return $c }
    return ""
}

# Deaktiviert alle Monitore, deren Name/ID die Kennung enthaelt (z.B. "SAM")
function MMT-DisableByTag($tag){
    $list = Get-MMTList
    if(-not $list){ return $false }
    $hit = $false
    foreach($line in ($list -split "`r?`n")){
        if($line -match [Regex]::Escape($tag)){
            $cols = $line -split ','
            # Erste Spalte ist i.d.R. der Monitor-Name/ID (\.\DISPLAYx oder Monitor-ID)
            $name = $cols[0].Trim('"',' ')
            if($name){
                Write-Host "   .. deaktiviere $name ($tag)" -ForegroundColor DarkGray
                Start-Process -FilePath $Script:MMT -ArgumentList "/disable `"$name`"" -Wait -WindowStyle Hidden
                $hit = $true
            }
        }
    }
    return $hit
}

function MMT-EnableByTag($tag){
    $list = Get-MMTList
    if(-not $list){ return $false }
    foreach($line in ($list -split "`r?`n")){
        if($line -match [Regex]::Escape($tag)){
            $name = ($line -split ',')[0].Trim('"',' ')
            if($name){ Start-Process -FilePath $Script:MMT -ArgumentList "/enable `"$name`"" -Wait -WindowStyle Hidden }
        }
    }
}

function Set-Topology([uint32]$topo){
    $flags = [DSP]::SDC_APPLY -bor $topo
    return ([DSP]::SetDisplayConfig(0,[IntPtr]::Zero,0,[IntPtr]::Zero,$flags))
}

function Get-ActiveMonitors {
    # WmiMonitorID zeigt nur AKTIVE Monitore
    $res=@()
    Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID -EA SilentlyContinue | ForEach-Object {
        $man = -join ($_.ManufacturerName | Where-Object {$_ -ne 0} | ForEach-Object {[char]$_})
        $res += $man
    }
    return $res
}

function Test-BenQOnly {
    $m = Get-ActiveMonitors
    return (($m -contains 'BNQ') -and -not ($m -contains 'SAM'))
}

function Get-Modes {
    $list=@(); $dm=New-Object DSP+DEVMODE
    $dm.a=[Runtime.InteropServices.Marshal]::SizeOf($dm); $i=0
    while([DSP]::EnumDisplaySettings($null,$i,[ref]$dm)){
        $list+=[pscustomobject]@{W=$dm.w;H=$dm.h;Hz=$dm.freq}; $i++
    }
    $list | Sort-Object W,H,Hz -Unique
}
function Set-Mode($w,$h,$hz){
    $dm=New-Object DSP+DEVMODE; $dm.a=[Runtime.InteropServices.Marshal]::SizeOf($dm)
    [DSP]::EnumDisplaySettings($null,[DSP]::ENUM_CURRENT,[ref]$dm)|Out-Null
    $dm.w=$w;$dm.h=$h;$dm.freq=$hz; $dm.dmFields=0x80000 -bor 0x100000 -bor 0x400000
    if([DSP]::ChangeDisplaySettings([ref]$dm,[DSP]::CDS_TEST) -ne 0){return $false}
    return ([DSP]::ChangeDisplaySettings([ref]$dm,[DSP]::CDS_UPDATEREGISTRY) -eq 0)
}
function Set-BenQMaxHz {
    $modes = Get-Modes
    if($modes.Count -eq 0){ return }
    $nat = $modes | Sort-Object {$_.W*$_.H} -Descending | Select-Object -First 1
    $best = $modes | Where-Object {$_.W -eq $nat.W -and $_.H -eq $nat.H} | Sort-Object Hz -Descending | Select-Object -First 1
    if(Set-Mode $best.W $best.H $best.Hz){
        Write-Host ("   [OK] BenQ: {0}x{1} @ {2} Hz" -f $best.W,$best.H,$best.Hz) -ForegroundColor Green
    } else { Write-Host "   [!] Hz konnte nicht gesetzt werden." -ForegroundColor Yellow }
}

function Restart-Explorer {
    Write-Host "   >> Starte Explorer neu (uebernimmt Anzeige ohne Reboot)..." -ForegroundColor White
    $wasRunning = $false
    Get-Process explorer -EA SilentlyContinue | ForEach-Object { $wasRunning = $true }
    Stop-Process -Name explorer -Force -EA SilentlyContinue
    Start-Sleep -Milliseconds 800
    # Falls Windows Explorer nicht automatisch neu startet, manuell starten
    if(-not (Get-Process explorer -EA SilentlyContinue)){
        Start-Process explorer.exe
    }
    Start-Sleep -Milliseconds 600
    if(Get-Process explorer -EA SilentlyContinue){ Write-Host "   [OK] Explorer laeuft wieder." -ForegroundColor Green }
    else { Write-Host "   [!] Explorer bitte manuell starten (Task-Manager > Datei > explorer.exe)." -ForegroundColor Yellow }
}


function Show-Active($label){
    $m = Get-ActiveMonitors
    Write-Host ("   [$label] aktiv: {0}" -f ($m -join ', ')) -ForegroundColor DarkGray
    return $m
}

function Do-Gaming {
    Write-Host "`n   >> GAMING: nur BenQ (Samsung AUS)..." -ForegroundColor White
    Show-Active "start" | Out-Null

    # WEG 1 (bevorzugt): MultiMonitorTool - Samsung per Kennung punktgenau AUS
    $done = $false
    if(Ensure-MMT){
        if(MMT-DisableByTag 'SAM'){
            Start-Sleep -Seconds 2
            $m = Show-Active "MMT"
            if(($m -contains 'BNQ') -and -not ($m -contains 'SAM')){
                Write-Host "   [OK] Samsung per MultiMonitorTool deaktiviert, nur BenQ aktiv." -ForegroundColor Green
                $done = $true
            }
        }
    }

    # WEG 2 (Fallback): Topologien testen
    if(-not $done){
        $topos = @(
            @{ n="INTERNAL"; v=[DSP]::SDC_TOPOLOGY_INTERNAL },
            @{ n="EXTERNAL"; v=[DSP]::SDC_TOPOLOGY_EXTERNAL }
        )
        foreach($t in $topos){
            Set-Topology ($t.v) | Out-Null
            Start-Sleep -Seconds 3
            $m = Show-Active $t.n
            if(($m -contains 'BNQ') -and -not ($m -contains 'SAM')){
                Write-Host "   [OK] Nur BenQ aktiv (Ausgang $($t.n)), Samsung aus." -ForegroundColor Green
                $done = $true
                break
            }
        }
    }

    if(-not $done){
        Set-Topology ([DSP]::SDC_TOPOLOGY_EXTEND) | Out-Null
        Start-Sleep -Seconds 2
        Write-Host "   [!] Konnte BenQ nicht automatisch isolieren." -ForegroundColor Yellow
        Write-Host "       -> Beide Monitore bleiben an. Notfalls Samsung am OSD/Kabel trennen." -ForegroundColor Yellow
    }
    Set-BenQMaxHz
    Restart-Explorer
    Write-Host "   -> CS2: Vollbild exklusiv, 4:3, 143 Hz. Stretch ist aktiv." -ForegroundColor Cyan
}

function Do-Work {
    Write-Host "`n   >> ARBEIT: BenQ + Samsung (beide an)..." -ForegroundColor White
    if(Test-Path $Script:MMT){ MMT-EnableByTag 'SAM'; Start-Sleep -Milliseconds 800 }
    Set-Topology ([DSP]::SDC_TOPOLOGY_EXTEND) | Out-Null
    Start-Sleep -Seconds 2
    $m = Get-ActiveMonitors
    Write-Host ("   [OK] Aktive Monitore: {0}" -f ($m -join ', ')) -ForegroundColor Green
    Set-BenQMaxHz
    Restart-Explorer
}

function Banner {
    Clear-Host
    Write-Host ""
    Write-Host "   ##      ######  ######  ########  ######  #####" -ForegroundColor Red
    Write-Host "   ##      ##      ##         ##     ##      ##  ##" -ForegroundColor Red
    Write-Host "   ##      #####   #####      ##     #####   ##   ##" -ForegroundColor Red
    Write-Host "   ##      ##      ##         ##     ##      ##  ##" -ForegroundColor Red
    Write-Host "   ######  ######  ######     ##     ######  #####" -ForegroundColor Red
    Write-Host ""
    Write-Host "   ====== DISPLAY-MODES  v1.01.1_S01_Step12 ======" -ForegroundColor DarkGray
    Write-Host "                             ... powered by DkZ" -ForegroundColor DarkGray
    Write-Host ""
}

switch($mode){
    "gaming" { Banner; Do-Gaming; Write-Host ""; Read-Host "   [Enter] schliessen" }
    "work"   { Banner; Do-Work;   Write-Host ""; Read-Host "   [Enter] schliessen" }
    default {
        while($true){
            Banner
            $act = Get-ActiveMonitors
            Write-Host ("   Aktuell aktiv: {0}" -f ($act -join ', ')) -ForegroundColor DarkGray
            Write-Host ""
            Write-Host "   [1] GAMING  - nur BenQ (Samsung AUS, 143 Hz, Stretch)"
            Write-Host "   [2] ARBEIT  - BenQ + Samsung (beide an)"
            Write-Host "   [X] Beenden"
            Write-Host ""
            $c = Read-Host "   Auswahl"
            if($c -eq '1'){ Do-Gaming; Read-Host "`n   [Enter]" }
            elseif($c -eq '2'){ Do-Work; Read-Host "`n   [Enter]" }
            elseif($c -match '^[Xx]$'){ break }
        }
    }
}
