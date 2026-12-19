$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows required' }
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, OSArchitecture | Out-Host
Get-Command py,python,winget -ErrorAction SilentlyContinue | Select-Object Name,Source | Out-Host
$root = Join-Path $HOME 'SO101'
$venv = Join-Path $root '.venv-061'
$python = Join-Path $venv 'Scripts\python.exe'
function Find-Python312 {
    foreach ($candidate in @($python, 'py', "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe", "$env:ProgramFiles\Python312\python.exe", 'python')) {
        if (!(Get-Command $candidate -ErrorAction SilentlyContinue)) { continue }
        $flags = @()
        if ($candidate -eq 'py') { $flags = @('-3.12') }
        $exe = & $candidate @flags -c "import sys,sysconfig; print(sys.executable if sys.version_info[:2]==(3,12) and sysconfig.get_platform()=='win-amd64' else '')"
        if ($LASTEXITCODE -eq 0 -and $exe) { return $exe }
    }
}
$base = Find-Python312
if (!$base) {
    winget install --id Python.Python.3.12 --exact --source winget --scope user --architecture x64
    $base = Find-Python312
    if (!$base) { throw 'Install Python 3.12 x64 from python.org and retry.' }
}
& $base -V
if (!(Test-Path $venv)) {
    & $base -m venv $venv
    if ($LASTEXITCODE) { throw 'venv creation failed' }
}
& $python -c "import sys,sysconfig; assert sys.prefix!=sys.base_prefix and sys.version_info[:2]==(3,12) and sysconfig.get_platform()=='win-amd64'"
if ($LASTEXITCODE) { throw 'Check existing virtual environment' }
& $python -m pip install --upgrade pip
if ($LASTEXITCODE) { throw 'pip upgrade failed' }
& $python -m pip install 'lerobot[core_scripts,feetech]==0.6.1'
if ($LASTEXITCODE) { throw 'Installation failed' }
& $python -m pip check
if ($LASTEXITCODE) { throw 'Dependency check failed' }
& $python -c "from importlib.metadata import version; import scservo_sdk, serial, lerobot.robots.so_follower, lerobot.motors.feetech; assert version('lerobot')=='0.6.1'; print('LeRobot',version('lerobot'),'Feetech',version('feetech-servo-sdk'))"
if ($LASTEXITCODE) { throw 'Robot import check failed' }
& $python -m serial.tools.list_ports -v
if ($LASTEXITCODE) { throw 'Serial port scan failed' }
Write-Host "Setup OK - $python"
