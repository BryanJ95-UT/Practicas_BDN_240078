"""Prepara las credenciales e inicializadores privados de Bryan, sin iniciar servicios."""
from pathlib import Path
import re
import secrets

def preparar() -> None:
    unidad = Path(__file__).resolve().parent
    repo = unidad.parent
    entorno = unidad / '.env'
    if not entorno.exists():
        plantilla = (unidad / '.env.example').read_text(encoding='utf-8')
        plantilla = re.sub(
            r'^([A-Z_]+PASSWORD)=.*$',
            lambda match: f'{match[1]}={secrets.token_hex(24)}',
            plantilla, flags=re.MULTILINE,
        )
        entorno.write_text(plantilla, encoding='utf-8')
        entorno.chmod(0o600)
    valores = dict(
        line.split('=', 1) for line in entorno.read_text(encoding='utf-8').splitlines()
        if line and not line.startswith('#') and '=' in line
    )
    cuentas = ['BRYAN', 'LUIS', 'ALAN', 'EMIGDIO', 'ANGEL', 'APPWEB']
    for cuenta in cuentas:
        clave = valores.get(f'{cuenta}_DB_PASSWORD', '')
        if not re.fullmatch(r'[a-zA-Z0-9_-]{20,}', clave):
            raise ValueError(f'Configura {cuenta}_DB_PASSWORD en Unidad01/.env antes de continuar')
    entradas = {
        'mysql-init/10-schema-roles.sql': 'Unidad01/mysql/init/10-schema-roles.sql',
        'postgres-init/10-schema-roles.sql': 'Unidad01/postgres/init/10-schema-roles.sql',
        'remote_users_privileges_creation.sql': 'Practica02/scripts/remote_users_privileges_creation.sql',
    }
    privado = repo / 'privado'
    privado.mkdir(exist_ok=True, mode=0o700)
    privado.chmod(0o700)
    for destino, origen in entradas.items():
        sql = (repo / origen).read_text(encoding='utf-8')
        for cuenta in cuentas:
            nombre = f'{cuenta}_DB_PASSWORD'
            sql = sql.replace(f'__{nombre}__', valores[nombre])
        archivo = privado / destino
        archivo.parent.mkdir(exist_ok=True, parents=True, mode=0o755)
        if archivo.parent != privado:
            archivo.parent.chmod(0o755)
        archivo.write_text(sql, encoding='utf-8')
        # Los motores leen el montaje con su propio UID. El padre privado/ (0700)
        # protege las claves en el host; el montaje es solo lectura en Compose.
        archivo.chmod(0o644 if destino.startswith(('mysql-init/', 'postgres-init/')) else 0o600)
    print('Entorno privado preparado. No se han iniciado contenedores ni ejecutado migraciones.')

if __name__ == '__main__':
    preparar()
