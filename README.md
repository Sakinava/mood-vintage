# Mood Vintage

Proyecto final de SC-504 Lenguajes de Bases de Datos, Universidad Fidélitas, Grupo 8.

Sistema de una tienda de ropa vintage: base de datos Oracle, aplicación de escritorio en Java y catálogo web conectado a la misma base.

## Contenido

| Carpeta | Qué tiene |
|---|---|
| `sql/` | Scripts del 01 al 25: tablas, lógica, permisos, pruebas, paquetes y reportes |
| `proyectoMood/` | Aplicación Java Swing (Maven) y la página web en `src/main/resources/web` |

## Instalar la base de datos

En SQL Developer, cada script completo con F5:

1. En `01_admin.sql` cambie `ESCRIBIR_UNA_CLAVE` por una clave propia para cada usuario y córralo con ADMIN.
2. Con MOOD_OWNER corra, en este orden: 02, 03, 04, 05, 10, 12, 16, 17, 19, 20, 22 y 24.

Si la base ya tenía hasta el 10, corra primero `GRANT CREATE VIEW TO MOOD_OWNER;` con ADMIN y siga desde el 12.

## Pruebas

| Tema | Script de prueba | Corrección |
|---|---|---|
| Integridad | 09 | 10 |
| Aislamiento | 11 (dos conexiones, por bloques) | 12 |
| Consistencia | 13 y 18 | 19 |
| Atomicidad | 15 (después del 16) | 16 |
| Mantenimiento | 21 y 23 | |
| Reportes | 25 (al final muestra la cantidad de objetos) | |

## Correr la aplicación

1. Descomprima el wallet de su base en `C:/Oracle`.
2. En `ConexionOracle.java` revise `WALLET` (la carpeta) y `ALIAS` (el nombre que aparece en `tnsnames.ora`).
3. Abra `proyectoMood` en NetBeans con JDK 17 o superior y ejecute `Main`. Pide la contraseña de MOOD_USER.
4. La página se abre en http://localhost:8090 y funciona mientras la ventana esté abierta.

El wallet y las contraseñas no se suben a este repositorio.
