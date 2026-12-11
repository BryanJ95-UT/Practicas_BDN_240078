$ErrorActionPreference = 'Stop'
$repoPath = Split-Path -Parent $PSScriptRoot
$keyDirectory = Join-Path $repoPath 'privado/ssh'
$keyPath = Join-Path $keyDirectory 'bdn240078_ed25519'
[System.IO.Directory]::CreateDirectory($keyDirectory) | Out-Null
if (-not (Test-Path -LiteralPath $keyPath)) {
    $keygenArguments = '-t ed25519 -f "' + $keyPath + '" -N "" -C bryan-bdn240078'
    $keygen = Start-Process -FilePath ssh-keygen -ArgumentList $keygenArguments -WindowStyle Hidden -Wait -PassThru
    if ($keygen.ExitCode -ne 0) { throw 'No se pudo generar la llave local.' }
}
Write-Output 'Escribe la contrasena de tu VPS solo en el aviso de SSH. No se guarda en el proyecto.'
$publicKey = [System.IO.File]::ReadAllText($keyPath + '.pub').Trim()
if ($publicKey -notmatch '^ssh-ed25519 [a-zA-Z0-9+/=]+(?: [a-zA-Z0-9_.-]+)?$') { throw 'El archivo de llave publica no tiene el formato esperado.' }
$encodedKey = [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($publicKey + "`n"))
# Solo viaja la llave publica. El comando evita comillas que Windows PowerShell 5 altera.
$installCommand = "umask 077; mkdir -p ~/.ssh; echo >> ~/.ssh/authorized_keys; echo $encodedKey | base64 -d >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"
& ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive bryan@179.236.231.145 $installCommand
if ($LASTEXITCODE -ne 0) { throw 'SSH no pudo habilitar la llave. Revisa la contrasena y el acceso a tu VPS.' }
& ssh -i $keyPath -o IdentitiesOnly=yes -o BatchMode=yes bryan@179.236.231.145 'echo Acceso_BDN_habilitado; test -d /home/bryan/universidad && echo Directorio_universidad_disponible'
if ($LASTEXITCODE -ne 0) { throw 'Revisar acceso o directorio universidad.' }
