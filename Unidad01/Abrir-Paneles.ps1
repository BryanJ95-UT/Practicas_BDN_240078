$ErrorActionPreference = 'Stop'
$repoPath = Split-Path -Parent $PSScriptRoot
$keyPath = Join-Path $repoPath 'privado/ssh/bdn240078_ed25519'
$pidPath = Join-Path $repoPath 'privado/despliegue/tunel_vps.pid'
$errorPath = Join-Path $repoPath 'privado/despliegue/tunel_vps.log'
if (-not (Test-Path -LiteralPath $keyPath)) { throw 'Primero habilita el acceso con Habilitar-AccesoVPS.ps1.' }
[System.IO.Directory]::CreateDirectory((Split-Path -Parent $pidPath)) | Out-Null
$listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
$occupied = @($listeners | Where-Object { $_.Port -in @(28078,28079) })
if ($occupied.Count -gt 0) {
    $knownProcess = $null
    if (Test-Path -LiteralPath $pidPath) {
        $knownProcess = Get-Process -Id ([int][System.IO.File]::ReadAllText($pidPath)) -ErrorAction SilentlyContinue
    }
    if ($knownProcess -and $knownProcess.ProcessName -eq 'ssh' -and $occupied.Count -eq 2) {
        Write-Output 'El tunel del laboratorio ya esta abierto.'
        Write-Output 'phpMyAdmin: http://127.0.0.1:28078/'
        Write-Output 'pgAdmin:    http://127.0.0.1:28079/'
        return
    }
    throw 'Los puertos locales 28078 o 28079 estan ocupados. No se modifico ningun proceso.'
}
$sshArguments = '-N -T -i "' + $keyPath + '" -o BatchMode=yes -o IdentitiesOnly=yes -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -L 127.0.0.1:28078:127.0.0.1:40078 -L 127.0.0.1:28079:127.0.0.1:40079 bryan@179.236.231.145'
$tunnelProcess = Start-Process -FilePath ssh -ArgumentList $sshArguments -WindowStyle Hidden -RedirectStandardError $errorPath -PassThru
for ($attempt=0; $attempt -lt 20; $attempt++) {
    Start-Sleep -Milliseconds 250
    $tunnelProcess.Refresh()
    if ($tunnelProcess.HasExited) { throw ([System.IO.File]::ReadAllText($errorPath)) }
    $listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
    if (@($listeners | Where-Object { $_.Port -in @(28078,28079) }).Count -eq 2) { break }
}
if (@($listeners | Where-Object { $_.Port -in @(28078,28079) }).Count -ne 2) { throw 'El tunel aun no responde. Revisa privado/despliegue/tunel_vps.log.' }
[System.IO.File]::WriteAllText($pidPath,[string]$tunnelProcess.Id)
Write-Output 'Tunel SSH del laboratorio abierto.'
Write-Output 'phpMyAdmin: http://127.0.0.1:28078/'
Write-Output 'pgAdmin:    http://127.0.0.1:28079/'
