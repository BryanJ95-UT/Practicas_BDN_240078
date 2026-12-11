# Unidad 1 · Infraestructura de Bryan Javier Gonzalez Paredes

Matrícula **240078** · Grupo **7A** · Docente Marco A. Ramírez Hernández.

[Inicio](../README.md) · [Guía de instalación](Reporte_Unidad1_240078.md)

El laboratorio está instalado en el VPS `179.236.231.145`, usuario SSH `bryan`, dentro de `/home/bryan/universidad/bdn240078`. MySQL, PostgreSQL, phpMyAdmin y pgAdmin utilizan contenedores y volúmenes propios del proyecto.

## Preparación

En el VPS se puede preparar la misma configuración con `python3 Unidad01/preparar_entorno.py` desde la raíz del proyecto. No sobrescribe un `.env` existente ni inicia servicios.

1. En la raíz del proyecto del VPS, ejecuta `python3 Unidad01/preparar_entorno.py` para generar `.env` y los inicializadores privados.
2. Inicia los servicios con `docker compose --env-file Unidad01/.env -f Unidad01/docker-compose.yml up -d --wait`.
3. Ejecuta `python3 Unidad01/instalar_practicas.py` para instalar el esquema, cargar los datos sintéticos y comprobar los cinco casos.
4. Obtén los conteos con `python3 Unidad01/verificar_entorno.py`.

La instalación actual ya completó estos pasos. Los [resultados reales](evidencias/verificacion_vps.txt) y el [resumen](evidencias/resumen_vps.json) corresponden al VPS de Bryan.

## Recursos

| Recurso | Uso |
|---|---|
| [Compose](docker-compose.yml) | Servicios, redes y volúmenes `bryan240078` |
| [Variables de ejemplo](.env.example) | Nombres de configuración sin claves reales |
| [Preparación privada](Preparar-Entorno.ps1) | Generación de claves e inicializadores |
| [SQL MySQL](mysql/init/10-schema-roles.sql) y [PostgreSQL](postgres/init/10-schema-roles.sql) | Plantillas de inicialización |
| [Consultas](sql/) | Comprobación de conexiones, roles y operaciones |

phpMyAdmin utiliza `127.0.0.1:40078` y pgAdmin `127.0.0.1:40079` dentro del VPS. Los motores SQL se comunican por la red interna de Compose. Los datos y la cuenta de Marco se conservan conforme a la configuración docente.

La preparación de archivos no inicia servicios ni ejecuta migraciones. El instalador utiliza exclusivamente los contenedores del proyecto `bryan240078`.

## Acceso SSH desde esta computadora

Ejecuta `powershell -NoProfile -File Unidad01/Habilitar-AccesoVPS.ps1` desde la raíz del proyecto. SSH solicita la contraseña en tu terminal y agrega la llave pública exclusiva del laboratorio. La llave privada permanece en `privado/ssh/`, fuera de GitHub, y no se transfiere al VPS.

El directorio de instalación previsto es `/home/bryan/universidad/bdn240078`. No se deben reutilizar volúmenes existentes sin revisar primero su contenido.

## Abrir los paneles desde Windows

Desde la raíz de este proyecto, ejecuta `powershell -NoProfile -File Unidad01/Abrir-Paneles.ps1`. El túnel usa la llave SSH del laboratorio y abre:

- [phpMyAdmin](http://127.0.0.1:28078/): usuario `bryan.javier`; clave `BRYAN_DB_PASSWORD`.
- [pgAdmin](http://127.0.0.1:28079/): correo `240078@utxicotepec.edu.mx`; clave `PGADMIN_DEFAULT_PASSWORD`.

En pgAdmin ya está registrado **Bryan 240078 - PostgreSQL**. Para conectar la base, usa `POSTGRES_PASSWORD`; la cuenta es `bryan240078_admin` y el host interno es `postgres`.

Las claves reales están en `Unidad01/.env` del VPS. La copia local de esta instalación está en `privado/despliegue/vps.env`. Ninguna de esas claves se publica en GitHub. El túnel debe volver a abrirse después de reiniciar la computadora.
