# Unidad 1 · Instalación y configuración de bases de datos

**Bryan Javier Gonzalez Paredes · Matrícula 240078 · Grupo 7A**

**Docente:** Marco A. Ramírez Hernández.

## Objetivo

Preparar PostgreSQL y MySQL con Docker Compose, administrar las bases mediante pgAdmin y phpMyAdmin y comprobar cuentas, roles y trazabilidad.

## Identificación del entorno

| Elemento | Configuración |
|---|---|
| Proyecto | `bryan240078` |
| Cuenta administradora de servicios | `bryan240078_admin` |
| Base de datos | `db_test` |
| Contenedores | `bryan240078_postgres`, `bryan240078_mysql`, `bryan240078_phpmyadmin`, `bryan240078_pgadmin` |
| Volúmenes | `bryan240078_postgres_data`, `bryan240078_mysql_data`, `bryan240078_pgadmin_data` |
| Red | `bryan240078_net` |
| Paneles | phpMyAdmin `40078`, pgAdmin `40079` |
| IP del VPS | `179.236.231.145` |
| Usuario SSH | `bryan` |

## Procedimiento

1. Generar `.env` y las copias SQL privadas con `Preparar-Entorno.ps1`.
2. Revisar el estado del VPS, puertos disponibles y respaldos necesarios.
3. Transferir los archivos y validar Compose.
4. Iniciar los servicios y verificar su salud con `docker compose ps`.
5. Registrar PostgreSQL en pgAdmin con host `postgres`, puerto `5432` y la cuenta de `.env`.
6. Acceder a MySQL desde phpMyAdmin con host `mysql` y la cuenta autorizada.
7. Ejecutar las consultas de `sql/` y registrar sus resultados reales.

## Validación pendiente

Las evidencias de conexión, las capturas de paneles y las pruebas de roles se incorporarán después de ejecutar el entorno en el VPS de Bryan. Este documento describe la configuración preparada.
