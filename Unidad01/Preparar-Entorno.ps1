param()
$ErrorActionPreference = 'Stop'
$repoPath = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $PSScriptRoot '.env'
$utf8 = [System.Text.UTF8Encoding]::new($false)
if (-not (Test-Path -LiteralPath $envPath)) {
    $template = [System.IO.File]::ReadAllText((Join-Path $PSScriptRoot '.env.example'))
    $template = [regex]::Replace($template, '(?m)^([A-Z_]+PASSWORD)=.*$', {
        param($match)
        $secretBytes = [byte[]]::new(24)
        $randomGenerator = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        try { $randomGenerator.GetBytes($secretBytes) } finally { $randomGenerator.Dispose() }
        $match.Groups[1].Value + '=' + [BitConverter]::ToString($secretBytes).Replace('-','').ToLowerInvariant()
    })
    [System.IO.File]::WriteAllText($envPath, $template, $utf8)
}
$values = @{}
foreach ($line in [System.IO.File]::ReadAllLines($envPath)) {
    if ($line -match '^([A-Z_]+)=(.*)$') { $values[$matches[1]] = $matches[2].Trim() }
}
$inputs = @{
    'mysql-init/10-schema-roles.sql' = 'Unidad01/mysql/init/10-schema-roles.sql'
    'postgres-init/10-schema-roles.sql' = 'Unidad01/postgres/init/10-schema-roles.sql'
    'remote_users_privileges_creation.sql' = 'Practica02/scripts/remote_users_privileges_creation.sql'
}
foreach ($entry in $inputs.GetEnumerator()) {
    $sql = [System.IO.File]::ReadAllText((Join-Path $repoPath $entry.Value))
    foreach ($account in @('BRYAN','LUIS','ALAN','EMIGDIO','ANGEL','APPWEB')) {
        $key = $account + '_DB_PASSWORD'
        if (-not $values.ContainsKey($key) -or $values[$key] -notmatch '^[a-zA-Z0-9_-]{20,}$') {
            throw "Define $key en Unidad01/.env con al menos 20 letras, numeros, guion o guion bajo."
        }
        $sql = $sql.Replace('__' + $key + '__', $values[$key])
    }
    $outputPath = Join-Path (Join-Path $repoPath 'privado') $entry.Key
    [System.IO.Directory]::CreateDirectory((Split-Path -Parent $outputPath)) | Out-Null
    [System.IO.File]::WriteAllText($outputPath, $sql, $utf8)
}
Write-Output 'Configuracion privada preparada. Las claves estan en Unidad01/.env y no se suben a GitHub.'
Write-Output 'Inicia el entorno desde Unidad01: docker compose --env-file .env up -d'
