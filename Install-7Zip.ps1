# Installs 7-Zip for all users on an Azure Image Builder Windows x64 VM.
$ErrorActionPreference = 'Stop'

$version = '26.06'
$installerUri = 'https://github.com/ip7z/7zip/releases/download/26.06/7z2606-x64.msi'
$workPath = Join-Path ([System.IO.Path]::GetTempPath()) ("aib-7zip-" + [guid]::NewGuid().ToString('N'))
$installerPath = Join-Path $workPath '7zip-x64.msi'
$installedExe = Join-Path $env:ProgramFiles '7-Zip\7z.exe'

New-Item -Path $workPath -ItemType Directory | Out-Null
try {
    Write-Output "Downloading 7-Zip $version (x64)."
    Invoke-WebRequest -Uri $installerUri -OutFile $installerPath -UseBasicParsing

    $arguments = '/i "{0}" /qn /norestart ALLUSERS=1' -f $installerPath
    $installer = Start-Process -FilePath 'msiexec.exe' -ArgumentList $arguments -Wait -PassThru
    if ($installer.ExitCode -notin @(0, 3010)) {
        throw "7-Zip installation failed. Windows Installer exit code: $($installer.ExitCode)."
    }
    if (-not (Test-Path -LiteralPath $installedExe -PathType Leaf)) {
        throw "7-Zip executable was not found at $installedExe after installation."
    }
    if ($installer.ExitCode -eq 3010) {
        Write-Warning 'Windows Installer reported that a restart is required (3010).'
    }

    Write-Output "7-Zip installed: $installedExe"
}
finally {
    if (Test-Path -LiteralPath $installerPath -PathType Leaf) {
        Remove-Item -LiteralPath $installerPath -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath $workPath -ErrorAction SilentlyContinue
}
