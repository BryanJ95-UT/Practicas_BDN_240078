# Unidad 1 · Infraestructura de Bryan Javier Gonzalez Paredes

Matrícula **240078** · Grupo **7A** · Docente Marco A. Ramírez Hernández.

[Inicio](../README.md) · [Guía de instalación](Reporte_Unidad1_240078.md)

El proyecto utiliza MySQL, PostgreSQL, phpMyAdmin y pgAdmin. El VPS es `179.236.231.145`, usuario SSH `bryan`. El directorio de prácticas es `/home/bryan/universidad`. El proyecto utiliza la subcarpeta `bdn240078` para mantener separados sus archivos. El despliegue está pendiente de habilitar el acceso SSH.

## Preparación

En el VPS se puede preparar la misma configuración con `python3 Unidad01/preparar_entorno.py` desde la raíz del proyecto. No sobrescribe un `.env` existente ni inicia servicios.

1. Ejecuta `pwsh -File ./Preparar-Entorno.ps1` desde esta carpeta.
2. El script genera claves distintas para cada servicio y cuenta en `.env`, y prepara los SQL en `../privado/`. Esos archivos están excluidos de Git.
3. Transfiere al VPS la configuración y las carpetas privadas mediante una conexión SSH autorizada.
4. Valida con `docker compose --env-file .env config --quiet` e inicia con `docker compose --env-file .env up -d`.
5. Guarda las salidas reales de las consultas en [evidencias](evidencias/).

## Recursos

| Recurso | Uso |
|---|---|
| [Compose](docker-compose.yml) | Servicios, redes y volúmenes `bryan240078` |
| [Variables de ejemplo](.env.example) | Nombres de configuración sin claves reales |
| [Preparación privada](Preparar-Entorno.ps1) | Generación de claves e inicializadores |
| [SQL MySQL](mysql/init/10-schema-roles.sql) y [PostgreSQL](postgres/init/10-schema-roles.sql) | Plantillas de inicialización |
| [Consultas](sql/) | Comprobación de conexiones, roles y operaciones |

phpMyAdmin utiliza el puerto **40078** y pgAdmin el **40079**. Los motores SQL se comunican por la red interna de Compose. Los datos y la cuenta de Marco se conservan conforme a la configuración docente.

La preparación de archivos no ejecuta migraciones ni modifica bases existentes. Antes de instalar en el VPS, se revisarán los servicios y volúmenes que ya tenga.

## Acceso SSH desde esta computadora

Ejecuta `powershell -NoProfile -File Unidad01/Habilitar-AccesoVPS.ps1` desde la raíz del proyecto. SSH solicita la contraseña en tu terminal y agrega la llave pública exclusiva del laboratorio. La llave privada permanece en `privado/ssh/`, fuera de GitHub, y no se transfiere al VPS.

El directorio de instalación previsto es `/home/bryan/universidad/bdn240078`. No se deben reutilizar volúmenes existentes sin revisar primero su contenido.
