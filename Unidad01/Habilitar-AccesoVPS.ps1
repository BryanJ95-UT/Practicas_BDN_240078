$ErrorActionPreference = 'Stop'
$repoPath = Split-Path -Parent $PSScriptRoot
$keyDirectory = Join-Path $repoPath 'privado/ssh'
$keyPath = Join-Path $keyDirectory 'bdn240078_ed25519'
[System.IO.Directory]::CreateDirectory($keyDirectory) | Out-Null
if (-not (Test-Path -LiteralPath $keyPath)) {
    & ssh-keygen -t ed25519 -f $keyPath -N '' -C 'bryan-bdn240078'
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo generar la llave local.' }
}
Write-Output 'Escribe la contrasena de tu VPS solo en el aviso de SSH. No se guarda en el proyecto.'
$installCommand = 'umask 077; mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys; key=$(tr -d "\r\n"); grep -qxF "$key" ~/.ssh/authorized_keys || printf "%s\n" "$key" >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys'
Get-Content -LiteralPath ($keyPath + '.pub') | & ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive bryan@179.236.231.145 $installCommand
if ($LASTEXITCODE -ne 0) { throw 'SSH no pudo habilitar la llave. Revisa la contrasena y el acceso a tu VPS.' }
& ssh -i $keyPath -o IdentitiesOnly=yes -o BatchMode=yes bryan@179.236.231.145 'printf "Acceso BDN habilitado\n"; test -d /home/bryan/universidad && printf "Directorio universidad disponible\n"'
if ($LASTEXITCODE -ne 0) { throw 'Revisar acceso o directorio universidad.' }
