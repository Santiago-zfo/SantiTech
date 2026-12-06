# SantiTech

Tienda de tecnología basada en Tienda SENA v2. Semana 4, Ruta B del curso Despliegue de Aplicaciones y Servicios en Contenedores Docker.

## Requisitos

Docker Desktop iniciado (contenedores Linux), Docker Compose v2 y PowerShell para los scripts. Desde la carpeta que contiene `compose.yaml`:

```powershell
.\scripts\desarrollo.ps1 Up
.\scripts\desarrollo.ps1 Estado
.\scripts\desarrollo.ps1 Comprobar
```

El script crea `.env` si falta y genera dos contraseñas locales distintas. En modo manual, copia `.env.example` a `.env`, cambia ambas contraseñas y ejecuta `docker compose config --quiet` y `docker compose up -d --build`. Mantén `.env` fuera del repositorio.

| Servicio | Imagen | Puerto en el equipo |
|---|---|---|
| Web | React/Vite compilado y servido por Nginx | 8080 |
| API | Node.js / Express | 3000, local |
| Base de datos | mysql:8.4 | ninguno, 3306 en la red de Compose |
| Adminer | adminer:4 | 8081, local |

Abre http://localhost:8080. Elige cada sugerencia en el formulario y pulsa **Agregar** para guardarla en MySQL. Los cinco productos son teclado mecánico TKL, mouse inalámbrico, audífonos Bluetooth, hub USB-C de 4 puertos y soporte ajustable para portátil. Un volumen nuevo empieza con el catálogo vacío.

En http://localhost:8081 selecciona MySQL, usa servidor `db`, el usuario y la contraseña de aplicación de `.env`, y base `tienda`. Abre la tabla `productos`. En el navegador, la tienda llama a `/api` por el mismo origen. Nginx reenvía las solicitudes a `api:3000` por la red de Compose.

## Práctica 1: persistencia y configuración

Registra al menos tres productos desde la página y captura el catálogo. Ejecuta `docker compose down`, `docker volume ls --filter name=santitech_datos` y `docker compose up -d --wait`. Comprueba que conservan los mismos identificadores. No uses `down -v` durante la prueba. Cambia `TIENDA_NOMBRE` en `.env`, ejecuta `docker compose up -d` y recarga la página. Restaura el nombre a SantiTech. No cambies las credenciales de un volumen inicializado sin actualizar primero las cuentas en MySQL.

## Práctica 2: servidor sin código y actualización

En desarrollo, ejecuta `docker compose down` para liberar los puertos 3000 y 8081. Inicia sesión con `docker login` cuando vayas a publicar. Con tu cuenta, ejecuta:

```powershell
.\scripts\imagenes.ps1 -Usuario TU_USUARIO -Version 2.0 -Publicar
.\scripts\imagenes.ps1 -Usuario TU_USUARIO -Version 2.1 -Publicar
```

La etiqueta de API se incorpora al construir. La versión 2.1 solo construye y publica la API. Copia `servidor-tienda` fuera del proyecto, copia su `.env.example` a `.env` y escribe tu usuario, contraseñas distintas a desarrollo, y `API_TAG=2.0` y `WEB_TAG=2.0`. Desde la carpeta del servidor:

```powershell
docker compose -f compose.prod.yaml config --quiet
docker compose -f compose.prod.yaml pull
docker compose -f compose.prod.yaml up -d --wait
docker compose -f compose.prod.yaml ps
```

Abre http://localhost o configura `WEB_PORT=8090` si el 80 está ocupado. Reinicia Docker Desktop desde su menú en la práctica y vuelve a comprobar el estado. Desde el proyecto, ejecuta `.\scripts\produccion.ps1 VersionAPI -Version 2.1 -Carpeta RUTA_SERVIDOR`, verifica http://localhost:3000/api/health, y repite con `-Version 2.0` para revertir. El script solo recrea la API en ese paso. El volumen `santitech-prod_datos` es independiente del volumen de desarrollo.

## Práctica 3: imágenes de la Ruta B

Ejecuta `.\scripts\imagenes.ps1 -Usuario TU_USUARIO -Version 3.0 -Publicar` para publicar las dos imágenes finales. Para desplegar esta versión, establece `API_TAG=3.0` y `WEB_TAG=3.0` en el servidor y vuelve a ejecutar pull y up. Los nombres de los repositorios son `TU_USUARIO/api-tienda` y `TU_USUARIO/web-tienda`. Registra los enlaces verificados en el Word.

## Autor

Proyecto académico SantiTech.
