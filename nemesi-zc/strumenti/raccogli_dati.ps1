# Nemesi ZC - fase 0. SOLA LETTURA sulla cartella del gioco.
# Scrive i risultati in una cartella accanto a questo script, mai dentro il gioco.
# Uso:
#   powershell -ExecutionPolicy Bypass -File .\raccogli_dati.ps1 -Gioco "D:\...\Star Wars Zero Company"
param(
    [Parameter(Mandatory = $true)][string]$Gioco,
    [string]$Uscita = (Join-Path $PSScriptRoot 'dati_nemesi')
)
$ErrorActionPreference = 'Stop'

$win64 = Join-Path (Join-Path (Join-Path $Gioco 'SWZeroCompany') 'Binaries') 'Win64'
$exe = Join-Path $win64 'SWZeroCompany.exe'
if (-not (Test-Path -LiteralPath $exe)) {
    Write-Host "ERRORE: non trovo $exe"
    Write-Host 'Indica la cartella che contiene SWZeroCompany (Steam > Gestisci > Sfoglia i file locali).'
    exit 1
}
$Gioco = (Resolve-Path -LiteralPath $Gioco).ProviderPath.TrimEnd('\', '/')
$uscitaPiena = [IO.Path]::GetFullPath($Uscita)
if ($uscitaPiena.StartsWith($Gioco, [StringComparison]::OrdinalIgnoreCase)) {
    Write-Host 'ERRORE: la cartella di uscita non deve stare dentro il gioco. Sposta lo script altrove.'
    exit 1
}
New-Item -ItemType Directory -Force -Path $uscitaPiena | Out-Null
$enc = New-Object Text.UTF8Encoding($false)

# Toglie il nome utente di Windows dai percorsi.
function Pulisci([string]$t) {
    return ($t -replace '(?i)([\\/]Users[\\/])[^\\/"]+', '$1<utente>')
}

# --- 1. Versioni, mod e firme ---
$r = New-Object Collections.Generic.List[string]
$info = Get-Item -LiteralPath $exe
$r.Add('Data raccolta: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
$r.Add('Cartella gioco: ' + (Pulisci $Gioco))
$r.Add('SWZeroCompany.exe: ' + $info.Length + ' byte, modificato ' + $info.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))
$r.Add('FileVersion: ' + $info.VersionInfo.FileVersion + ' | ProductVersion: ' + $info.VersionInfo.ProductVersion)
$nomeCartella = Split-Path $Gioco -Leaf
$steamapps = Split-Path (Split-Path $Gioco -Parent) -Parent
if ($steamapps -and (Test-Path -LiteralPath $steamapps)) {
    foreach ($m in @(Get-ChildItem -LiteralPath $steamapps -Filter 'appmanifest_*.acf' -ErrorAction SilentlyContinue)) {
        $testo = [IO.File]::ReadAllText($m.FullName)
        if ($testo -match ('"installdir"\s+"' + [regex]::Escape($nomeCartella) + '"') -and $testo -match '"buildid"\s+"(\d+)"') {
            $r.Add('Steam buildid: ' + $Matches[1])
        }
    }
}
foreach ($f in 'dwmapi.dll', 'ue4ss\UE4SS.dll', 'ue4ss\UE4SS-settings.ini', 'SWZeroCompany.pdb') {
    $r.Add($f + ': ' + $(if (Test-Path -LiteralPath (Join-Path $win64 $f)) { 'presente' } else { 'ASSENTE' }))
}
$ue = Join-Path $win64 'ue4ss'
foreach ($sub in 'UE4SS_Signatures', 'Mods') {
    $r.Add('')
    $r.Add('[' + $sub + ']')
    $d = Join-Path $ue $sub
    if (Test-Path -LiteralPath $d) {
        foreach ($v in @(Get-ChildItem -LiteralPath $d | Sort-Object Name)) {
            $a = if ($v.PSIsContainer -and (Test-Path -LiteralPath (Join-Path $v.FullName 'enabled.txt'))) { '  (enabled.txt)' } else { '' }
            $r.Add('  ' + $v.Name + $a)
        }
    } else { $r.Add('  ASSENTE') }
}
$modsTxt = Join-Path (Join-Path $ue 'Mods') 'mods.txt'
if (Test-Path -LiteralPath $modsTxt) { $r.Add(''); $r.Add('[mods.txt]'); $r.Add([IO.File]::ReadAllText($modsTxt)) }

# --- 2. Log di UE4SS ---
$log = Join-Path $ue 'UE4SS.log'
if (Test-Path -LiteralPath $log) {
    $fs = New-Object IO.FileStream($log, 'Open', 'Read', 'ReadWrite')
    $sr = New-Object IO.StreamReader($fs)
    try { [IO.File]::WriteAllText((Join-Path $uscitaPiena 'UE4SS.log'), (Pulisci $sr.ReadToEnd()), $enc) } finally { $sr.Dispose() }
} else { $r.Add('UE4SS.log: ASSENTE') }

foreach ($f in 'nemesi.log', 'nemesi.precedente.log') {
    $p = Join-Path (Join-Path (Join-Path $ue 'Mods') 'NemesiZC') $f
    if (Test-Path -LiteralPath $p) {
        $fs = New-Object IO.FileStream($p, 'Open', 'Read', 'ReadWrite')
        $sr = New-Object IO.StreamReader($fs)
        try { [IO.File]::WriteAllText((Join-Path $uscitaPiena $f), (Pulisci $sr.ReadToEnd()), $enc) } finally { $sr.Dispose() }
    }
}

# --- 3. Filtro del dump degli oggetti ---
$dump = @((Join-Path $ue 'UE4SS_ObjectDump.txt'), (Join-Path $win64 'UE4SS_ObjectDump.txt')) |
    Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
$r.Add('')
if ($dump) {
    $di = Get-Item -LiteralPath $dump
    $r.Add('ObjectDump: ' + $di.Length + ' byte, creato ' + $di.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))
    if ($di.LastWriteTime -lt $info.LastWriteTime) { $r.Add('ATTENZIONE: il dump e'' piu'' vecchio del gioco. Rifallo.') }
    $opt = [Text.RegularExpressions.RegexOptions]'Compiled, CultureInvariant'
    # Solo definizioni (classi, funzioni, campi, enum), non le singole istanze.
    $def = New-Object regex('^\[[0-9A-Fa-f]+\] (\S*Class|Function|\S*Property|ScriptStruct|UserDefinedStruct|Enum|UserDefinedEnum|DelegateFunction|SparseDelegateFunction) (/(Script|Game)/\S+)', $opt)
    $mio = New-Object regex('^/Script/(Bruno|BitReactor|BR[A-Z]|SWZ|ZeroCompany)', $opt)
    $parole = New-Object regex('(?i)death|dead|dying|kill|defeat|down(ed|state)|incapacit|damage|instigat|causer|attack|melee|grenade|explos|sniper|flank|cover|overwatch|mission|encounter|spawn|recruit|roster|rank|elite|boss|nemesis|faction|team|health|campaign|savegame|popup', $opt)
    # Materiali e pezzi di personaggio che possono servire per cicatrici, bruciature e colori.
    $aspetto = New-Object regex('^\[[0-9A-Fa-f]+\] \S*(Material\S*|Customization\S*|PartDef\S*) /Game/\S*(?i:scar|burn|scorch|wound|blood|dirt|damage|scratch|wear|decal|overlay|paint|color|preset|cape|helmet|pauldron)', $opt)
    # Animazioni utili per soccorrere o trasportare un ferito.
    $anim = New-Object regex('^\[[0-9A-Fa-f]+\] Anim(Montage|Sequence|Composite) /Game/\S*(?i:carr(y|ied)|drag|haul|shoulder|rescue|revive|downed|wounded|injur|limp|crawl|stretcher|corpse|body|lift|pickup|help)', $opt)
    $moduli = @{}
    $righe = 0; $tenute = 0
    $fs = New-Object IO.FileStream($dump, 'Open', 'Read', 'ReadWrite')
    $sr = New-Object IO.StreamReader($fs)
    $sw = New-Object IO.StreamWriter((Join-Path $uscitaPiena 'dump_filtrato.txt'), $false, $enc)
    try {
        while ($null -ne ($l = $sr.ReadLine())) {
            $righe++
            $m = $def.Match($l)
            if (-not $m.Success) { if ($aspetto.IsMatch($l) -or $anim.IsMatch($l)) { $sw.WriteLine($l); $tenute++ }; continue }
            $p = $m.Groups[2].Value
            if ($m.Groups[3].Value -eq 'Script') {
                $mod = $p.Substring(8).Split('.')[0]
                $moduli[$mod] = 1 + [int]$moduli[$mod]
                if (-not $mio.IsMatch($p)) { continue }
            }
            # Classi e funzioni native del gioco: tutte. Il resto: solo se contiene una parola utile.
            $nativa = $m.Groups[3].Value -eq 'Script' -and $m.Groups[1].Value -match 'Class$|Function$|Enum$'
            $classeGioco = $m.Groups[3].Value -eq 'Game' -and $m.Groups[1].Value -match 'Class$'
            if ($nativa -or $classeGioco -or $parole.IsMatch($p)) { $sw.WriteLine($l); $tenute++ }
        }
    } finally { $sw.Dispose(); $sr.Dispose() }
    $r.Add("Righe lette: $righe | righe tenute: $tenute")
    $r.Add('')
    $r.Add('[Moduli /Script/ trovati]')
    foreach ($k in ($moduli.Keys | Sort-Object)) { $r.Add('  ' + $k + ': ' + $moduli[$k]) }
} else { $r.Add('ObjectDump: ASSENTE (in gioco premi Ctrl+J, poi rilancia questo script)') }

[IO.File]::WriteAllText((Join-Path $uscitaPiena 'riepilogo.txt'), (($r -join "`r`n") + "`r`n"), $enc)
$zip = $uscitaPiena + '.zip'
Compress-Archive -Path (Join-Path $uscitaPiena '*') -DestinationPath $zip -Force
Write-Host "Fatto. Mandami questo file: $zip"
