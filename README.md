# AgendaTurnos · Pipeline CI/CD con monitoreo

Portal web de información y solicitud de horas médicas para una red de centros de atención ambulatoria.
Proyecto de la Tarea de la Semana 8 (Unidad 3) del ramo **DevOps (IACC)**.

Es un sitio **estático** servido con **Nginx** dentro de un contenedor **Docker**, levantado con **Docker Compose** en el puerto **8080**.
El portal muestra especialidades, horarios disponibles simulados, un formulario de solicitud de hora (de demostración, no envía datos) y el estado general del servicio.
La ruta `verificacion.html` sirve para comprobar que el servicio está operativo.

> No usa API, base de datos ni servicios cloud. El *deploy* del pipeline es una simulación controlada dentro del runner de GitHub Actions.

## Estructura

```
agendaturnos-devops/
├── .github/workflows/ci-cd.yml   # Pipeline CI/CD comentado (build -> test -> deploy)
├── src/
│   ├── index.html                # Portal: especialidades, horarios, formulario y estado
│   ├── verificacion.html         # Ruta de verificación del servicio ("ESTADO: OK")
│   ├── 404.html                  # Página para rutas inexistentes (responde 404)
│   ├── styles.css
│   └── app.js
├── nginx/default.conf            # Nginx: log con tiempo de respuesta, cabeceras y 404
├── tests/test_contenido.sh       # Pruebas de contenido (sin Docker)
├── scripts/
│   ├── verificar_servicio.sh     # Prueba /, verificacion.html y una ruta inexistente
│   └── generar_carga.sh          # Genera N solicitudes y muestra código y tiempo
├── docs/pipeline.png             # Esquema del pipeline
├── Dockerfile
├── compose.yaml
├── .env.example
└── .gitignore
```

## Requisitos

- Docker Desktop iniciado (Docker Compose v2)
- Git y un navegador
- `curl` en la terminal (incluido en macOS, Linux y Windows 10/11 como `curl.exe`)

## Ejecución local

```bash
git clone https://github.com/airiartem-code/agendaturnos-devops.git
cd agendaturnos-devops

sh tests/test_contenido.sh          # 1. pruebas de contenido
docker compose config --quiet       # 2. validar compose.yaml
docker compose up -d --build        # 3. construir y levantar
docker compose ps                   # 4. debe decir "healthy"
```

- Portal: <http://localhost:8080>
- Verificación: <http://localhost:8080/verificacion.html>

```bash
sh scripts/verificar_servicio.sh    # /, verificacion.html y ruta inexistente (404)
```

## Monitoreo

```bash
docker logs agendaturnos-web                  # eventos y solicitudes (formato con rt=tiempo de respuesta)
docker stats --no-stream agendaturnos-web     # CPU, memoria, red, I/O de bloque y PIDs
sh scripts/generar_carga.sh 20                # 20 solicitudes controladas a la página principal
```

Para detener y limpiar:

```bash
docker compose down --volumes
```

## Pipeline CI/CD (GitHub Actions)

| Job | Cuándo corre | Qué valida | Qué lo detiene |
|-----|--------------|------------|----------------|
| **build** | PR a main, push a main | `docker compose config`, construcción de la imagen, `nginx -t` | YAML inválido, error de build o de configuración de Nginx |
| **test** (`needs: build`) | PR a main, push a main | Pruebas de contenido; contenedor de prueba: `/` 200, `verificacion.html` 200 con "ESTADO: OK", ruta inexistente 404 | Cualquier comprobación fallida |
| **deploy** (`needs: test`) | Solo push a main | `docker compose up --wait` (healthy), `ps`, `verificacion.html`, 20 solicitudes HTTP 200, `docker stats`, logs, limpieza | Healthcheck sin éxito, verificación fallida o una respuesta distinta de 200 |

Las evidencias del deploy (estado, verificación, respuestas, stats y logs) se publican como artefacto `evidencias-deploy-N`.

## Seguridad

- No se versiona `.env` (ver `.gitignore`); `.env.example` solo trae valores de ejemplo sin secretos.
- El workflow usa permisos mínimos (`contents: read`).
- El formulario no envía ni almacena datos personales.

## Autor

Andrés Iriarte · Ingeniería en Informática · IACC 2026
