# Mozaika / Windows.  irm https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.ps1 | iex
# No questions: $env:MOZAIKA_YES=1; language: $env:MOZAIKA_LANG='bg' or 'en'
& {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $raw = 'https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.sh'
  $feed = if ($env:MOZAIKA_FEED) { $env:MOZAIKA_FEED } else { 'https://github.com/eddiekoysie-cmd/mozaika/releases/latest/download/' }
  $uv = '0.14.0'; $yes = [bool]$env:MOZAIKA_YES
  $lang = if ($env:MOZAIKA_LANG) { $env:MOZAIKA_LANG } elseif ((Get-UICulture).Name -like 'bg*') { 'bg' } else { 'en' }
  if (-not $yes -and -not $env:MOZAIKA_LANG) { $a = Read-Host 'Език / Language:  1) Български  2) English  [1]'; $lang = if ($a -eq '2') { 'en' } else { 'bg' } }
  function Say($bg, $en) { if ($lang -eq 'bg') { Write-Host $bg } else { Write-Host $en } }
  if (-not $yes) {
    Write-Host ''; Say 'Къде да работи Мозайка?' 'Where should Mozaika run?'
    Say '  1) На този компютър' '  1) On this computer'
    Say '  2) На мой сървър с Linux (свързвам се през SSH)' '  2) On my own Linux server (I connect over SSH)'
    if ((Read-Host '[1]') -eq '2') {
      Say 'Адрес на сървъра, например ivan@192.168.1.20:' 'Server address, for example john@192.168.1.20:'; $h = Read-Host
      if ($h -notmatch '^[A-Za-z0-9][A-Za-z0-9@._:%-]*$') { throw 'Bad address / Невалиден адрес' }
      ssh -t $h "curl -fsSL --retry 3 '$raw' | sh -s -- --server --lang $lang"; return
    }
  }
  $arm = $env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  function Sha($f) { $h = [Security.Cryptography.SHA256]::Create(); $s = [IO.File]::OpenRead($f); try { ([BitConverter]::ToString($h.ComputeHash($s)) -replace '-', '').ToLower() } finally { $s.Dispose() } }
  $arch, $sum = if ($arm) { 'aarch64', '8499027486706f43a068b484e8ff22cc2eafe84d9207da46de848832544ff404' } else { 'x86_64', '4599e5fcab7f4eb1c1524c2ead0a95f825971b5d32015cdc22477193b4b7e27f' }
  $base = Join-Path $env:LOCALAPPDATA 'Mozaika'; $tmp = Join-Path ([IO.Path]::GetTempPath()) ('mozaika-' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Force -Path "$base\bin", $tmp | Out-Null
  $keep = @{}; foreach ($k in 'UV_PYTHON_INSTALL_DIR', 'UV_CACHE_DIR', 'UV_NO_CONFIG', 'UV_PYTHON_PREFERENCE', 'UV_PYTHON_INSTALL_BIN', 'PYTHONUTF8') { $keep[$k] = [Environment]::GetEnvironmentVariable($k) }
  try {
    Write-Host ''; Say 'Свалям…' 'Downloading…'
    $exe = "$base\bin\uv.exe"; $have = if (Test-Path $exe) { ((& $exe --version) -split ' ')[1] }
    if ($have -ne $uv) {
      Invoke-WebRequest -UseBasicParsing "https://github.com/astral-sh/uv/releases/download/$uv/uv-$arch-pc-windows-msvc.zip" -OutFile "$tmp\uv.zip"
      if ((Sha "$tmp\uv.zip") -ne $sum) { throw 'Checksum mismatch / Грешна контролна сума' }
      [IO.Compression.ZipFile]::ExtractToDirectory("$tmp\uv.zip", "$tmp\uv"); Copy-Item -Force "$tmp\uv\uv.exe" $exe
    }
    Invoke-WebRequest -UseBasicParsing ($feed + 'mozaika.zip') -OutFile "$tmp\mozaika.zip"
    $env:UV_PYTHON_INSTALL_DIR = "$base\python"; $env:UV_CACHE_DIR = "$base\cache"; $env:UV_NO_CONFIG = '1'; $env:UV_PYTHON_PREFERENCE = 'only-managed'; $env:UV_PYTHON_INSTALL_BIN = '0'; $env:PYTHONUTF8 = '1'
    $py = "$base\runtime\Scripts\python.exe"
    if (-not (Test-Path $py)) { & $exe venv -q --python 3.14 "$base\runtime"; if ($LASTEXITCODE) { throw 'Python setup failed / Python не можа да се подготви' } }
    [IO.Compression.ZipFile]::ExtractToDirectory("$tmp\mozaika.zip", "$tmp\new")
    $opt = @('install', '--base', $base, '--package', "$tmp\mozaika.zip", '--lang', $lang); if ($yes) { $opt += '--yes' }
    & $py "$tmp\new\install\manage.py" @opt
    if ($LASTEXITCODE) { throw 'Installation failed / Инсталацията не успя' }
  } finally {
    foreach ($k in $keep.Keys) { [Environment]::SetEnvironmentVariable($k, $keep[$k]) }
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
  }
}
