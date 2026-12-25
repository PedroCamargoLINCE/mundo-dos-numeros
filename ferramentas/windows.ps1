# Abre o programa exportado num Windows de verdade, como uma pessoa abriria: extrai o zip, espera o título, começa um jogo,
# anda, fecha pelo X, abre de novo e continua. Leva uns dois minutos, e nesse tempo o teclado é dele. Fotografa cada passo em fotos/. Usado pelo GitHub (.github/workflows/testes.yml).
#   pwsh ferramentas/windows.ps1 <pasta com o .zip>
param([string]$Pasta = "exportado")
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class W {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte sc, uint f, UIntPtr x);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint c, uint t);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  public struct R { public int E, C, D, B; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  public static void Tecla(byte vk, int ms, bool ext) { byte s = (byte)MapVirtualKey(vk, 0); uint e = ext ? 1u : 0u; keybd_event(vk, s, e, UIntPtr.Zero); System.Threading.Thread.Sleep(ms); keybd_event(vk, s, e | 2u, UIntPtr.Zero); }
}
"@
[W]::SetProcessDPIAware() | Out-Null
# 1366x768 é a tela do notebook do Pedro, e a que mais aperta: a janela inteira, com barra de título, tem de caber nela
if ($env:CI) { try { Set-DisplayResolution -Width 1366 -Height 768 -Force } catch { "resolução: $_" } }
$falhas = @()
New-Item -ItemType Directory -Force fotos | Out-Null
# O jogo grava dentro de APPDATA. Aqui ele recebe uma pasta só do teste: os jogos salvos de quem usa o computador ficam intocados.
$env:APPDATA = Join-Path ([IO.Path]::GetTempPath()) "crime-de-somar-teste-$PID"
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$dados = Join-Path $env:APPDATA "Godot\app_userdata\O Crime de Somar"
$zip = Get-ChildItem $Pasta -Filter *.zip | Select-Object -First 1
Expand-Archive $zip.FullName -DestinationPath programa -Force
$exe = Get-ChildItem programa -Recurse -Filter *.exe | Select-Object -First 1
"$($zip.Name) -> $($exe.Name), $([math]::Round($exe.Length/1MB)) MB, versão $($exe.VersionInfo.FileVersion), $($exe.VersionInfo.ProductName)"

function Foto($nome) {
  $r = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  if (-not $env:CI) { # no computador de alguém, só a janela do jogo entra na foto, e só se ela estiver na frente
    if ([W]::GetForegroundWindow() -ne $script:janela) { "foto $nome pulada: o jogo não está na frente"; return }
    $w = New-Object W+R; [W]::GetWindowRect($script:janela, [ref]$w) | Out-Null
    $r = [System.Drawing.Rectangle]::Intersect([System.Drawing.Rectangle]::FromLTRB($w.E, $w.C, $w.D, $w.B), [System.Windows.Forms.SystemInformation]::VirtualScreen)
  }
  $b = New-Object System.Drawing.Bitmap $r.Width, $r.Height
  $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.Location, [System.Drawing.Point]::Empty, $r.Size)
  $b.Save((Join-Path (Resolve-Path fotos) "$nome.png")); $cores = @{}
  for ($i = 0; $i -lt 600; $i++) { $cores[$b.GetPixel((Get-Random -Maximum $b.Width), (Get-Random -Maximum $b.Height)).ToArgb()] = 1 }
  $g.Dispose(); $b.Dispose(); "foto $nome, $($cores.Count) cores"
}
# Tecla nenhuma sai se o jogo não estiver na frente: ela cairia na janela que a pessoa está usando.
function Tecla($vk, $ms = 90, $ext = $false) {
  if ([W]::GetForegroundWindow() -ne $script:janela) { throw "o jogo saiu da frente; parei de apertar teclas" }
  [W]::Tecla($vk, $ms, $ext); Start-Sleep -Milliseconds 350
}
function Abrir() {
  $p = Start-Process $exe.FullName -PassThru; $t = Get-Date
  while ($p.MainWindowHandle -eq 0 -and -not $p.HasExited -and ((Get-Date) - $t).TotalSeconds -lt 60) { Start-Sleep -Milliseconds 300; $p.Refresh() }
  if ($p.HasExited) { throw "o programa fechou sozinho ao abrir, código $($p.ExitCode)" }
  if ($p.MainWindowHandle -eq 0) { throw "a janela não apareceu em 60 segundos" }
  "janela em $([math]::Round(((Get-Date) - $t).TotalSeconds, 1)) s: $($p.MainWindowTitle)" | Out-Host
  Start-Sleep 5; $p.Refresh() # sem placa de vídeo a Godot troca de janela logo ao abrir
  $script:janela = $p.MainWindowHandle; [W]::SetForegroundWindow($script:janela) | Out-Null; Start-Sleep 1
  return $p
}
function Cabe() {
  $w = New-Object W+R; [W]::GetWindowRect($script:janela, [ref]$w) | Out-Null; $a = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
  "janela de ($($w.E), $($w.C)) a ($($w.D), $($w.B)); área livre de ($($a.Left), $($a.Top)) a ($($a.Right), $($a.Bottom))"
  if ($w.C -lt $a.Top -or $w.E -lt $a.Left - 10 -or $w.D -gt $a.Right + 10 -or $w.B -gt $a.Bottom + 10) { $script:falhas += "a janela sai da tela" }
}
function Vivo($p, $onde) { $p.Refresh(); if ($p.HasExited) { throw "o programa caiu em: $onde (código $($p.ExitCode))" }; if (-not $p.Responding) { $script:falhas += "não responde em: $onde" } }
function Fechar($p) {
  $p.CloseMainWindow() | Out-Null
  if (-not $p.WaitForExit(15000)) { $script:falhas += "não fechou pelo X"; $p.Kill() } elseif ($p.ExitCode -ne 0) { $script:falhas += "fechou com código $($p.ExitCode)" }
}
try {
  $p = Abrir; Cabe; Foto "1-titulo"; Vivo $p "título"
  Tecla 0x0D; Start-Sleep 2; Tecla 0x0D; Start-Sleep 5; Foto "2-comeco"; Vivo $p "começo"          # Novo jogo, Caderno 1
  for ($i = 0; $i -lt 60; $i++) { Tecla 0x5A 60 }; Foto "3-falas"; Vivo $p "falas"                  # Z passa as falas
  foreach ($d in 0x28, 0x27, 0x26, 0x25) { Tecla $d 500 $true }; Foto "4-andando"; Vivo $p "andando" # setas
  Tecla 0x7A; Start-Sleep 3; Foto "5-tela-cheia"; Vivo $p "tela cheia"; Tecla 0x7A; Start-Sleep 2   # F11 vai e volta
  Tecla 0x43; Start-Sleep 2; Foto "6-caderno"; Tecla 0x58; Vivo $p "caderno"                        # C abre, X fecha
  Fechar $p
  $salvo = Join-Path $dados "caderno_1.json"
  if (Test-Path $salvo) { $j = Get-Content $salvo -Raw | ConvertFrom-Json; "salvo em $($j.mapa), $($j.tempo) s de jogo" } else { $falhas += "não salvou o jogo" }
  $p = Abrir; Foto "7-titulo-de-novo"; Tecla 0x0D; Start-Sleep 5; Foto "8-continuar"; Vivo $p "continuar"; Fechar $p
} catch { $falhas += "$_"; try { Foto "erro" } catch {}; Get-Process | Where-Object { $_.Path -eq $exe.FullName } | Stop-Process -Force -ErrorAction SilentlyContinue }
$logs = Get-ChildItem (Join-Path $dados "logs") -Filter *.log -ErrorAction SilentlyContinue
foreach ($l in $logs) { "--- $($l.Name)"; $t = Get-Content $l.FullName; $t | Select-Object -First 40; Copy-Item $l.FullName fotos; if ($t -match "SCRIPT ERROR|SHADER ERROR|CrashHandler") { $falhas += "erro no registro $($l.Name)" } }
if (-not $logs) { "sem registros em $dados" }
# em tela cheia, com placa de vídeo de verdade, a foto sai velha: quem diz se o desenho encheu a tela é o próprio jogo
$telas = @($logs | ForEach-Object { Get-Content $_.FullName -Encoding UTF8 } | Select-String 'tela: janela (\(.+?\)), desenho (\(.+?\))')
if ($telas.Count -lt 2) { $falhas += "o jogo não anotou a ida e a volta da tela cheia" }
foreach ($m in $telas) { if ($m.Matches[0].Groups[1].Value -ne $m.Matches[0].Groups[2].Value) { $falhas += "o jogo não desenha na janela inteira: $($m.Line)" } }
# folha com todas as fotos, em texto no registro: quem trabalha de longe só alcança o registro
$fs = Get-ChildItem fotos -Filter *.png | Sort-Object Name; $n = [math]::Ceiling($fs.Count / 2)
$folha = New-Object System.Drawing.Bitmap 1600, (450 * [math]::Max(1, $n)); $g = [System.Drawing.Graphics]::FromImage($folha); $g.InterpolationMode = "HighQualityBicubic"
for ($i = 0; $i -lt $fs.Count; $i++) { $im = [System.Drawing.Image]::FromFile($fs[$i].FullName); $g.DrawImage($im, ($i % 2) * 800, [math]::Floor($i / 2) * 450, 800, 450); $im.Dispose() }
$g.Dispose(); $folha.Save((Join-Path (Resolve-Path fotos) "folha.jpg"), [System.Drawing.Imaging.ImageFormat]::Jpeg)
if ($env:CI) { "::group::folha.jpg em base64"; $b = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path (Resolve-Path fotos) "folha.jpg"))); for ($i = 0; $i -lt $b.Length; $i += 4000) { "@@" + $b.Substring($i, [math]::Min(4000, $b.Length - $i)) }; "::endgroup::" }
if ($falhas) { $falhas | ForEach-Object { "::error::$_" }; exit 1 }
"O programa abriu, jogou, salvou, fechou e continuou."
