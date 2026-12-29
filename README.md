# Dockerized Minecraft Server (Forge 1.20.1)

![Docker](https://img.shields.io/badge/Docker-Hardened-2496ED?logo=docker&logoColor=white)
![Minecraft](https://img.shields.io/badge/Minecraft-Forge_1.20.1-62B47A)
![Arch](https://img.shields.io/badge/Arch-AMD64%20%7C%20ARM64-0F172A)
![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)

Despliegue **endurecido, reproducible y listo para producción** de un servidor **Minecraft Forge 1.20.1** con Docker Compose, gestión automática de mods desde Modrinth, servicio `systemd` de usuario y scripts de operación (`backup`, `console`, `logs`, `whitelist`).

---

## Medidas de seguridad (*Container Hardening*)

| Control | Implementación |
| :--- | :--- |
| **Imagen fijada** | `itzg/minecraft-server:java17` (sin depender del tag flotante `latest`). |
| **Sin escalada de privilegios** | `security_opt: ["no-new-privileges:true"]`, `cap_drop: [ALL]` y únicamente `CHOWN/SETUID/SETGID` para el ajuste inicial de volúmenes. |
| **Control de acceso** | `ONLINE_MODE=true`, `ENABLE_WHITELIST=true` y `ENFORCE_WHITELIST=true` activados por defecto. |
| **RCON aislado** | Puerto `25575` **nunca publicado al host**; acceso exclusivamente interno vía `docker exec` (`./scripts/console.sh`). |
| **Secretos obligatorios** | `RCON_PASSWORD` exigido desde `.env` (`chmod 600 .env`) sin contraseñas por defecto en el repositorio. |
| **Healthcheck nativo** | `mc-health` monitoriza la salud del servidor continuamente. |

---

## Mods incluidos (Modrinth)

- **Create** — Automatización, ingeniería y cinética.
- **Just Enough Items (JEI)** — Visor de recetas.
- **Serene Seasons** (+ **GlitchCore**) — Estaciones y fertilidad dinámica.
- **Chunky** — Pre-generación de *chunks* para reducir *lag*.

---

## Inicio rápido

```bash
# 1. Clonar el repositorio
git clone https://github.com/4n0m4l14/minecraft-dockerized-server.git
cd minecraft-dockerized-server

# 2. Preparar .env seguro y carpetas locales
make setup
# Genera una contraseña RCON segura y edita .env:
openssl rand -hex 24
nano .env

# 3. Arrancar el servidor
make start
```

---

## Comandos de gestión (`Makefile`)

| Comando | Acción |
| :--- | :--- |
| `make setup` | Crea `.env` (`chmod 600`) desde `.env.example` y las carpetas `data/` y `mods/`. |
| `make start` / `make stop` | Inicia o detiene el contenedor de forma limpia. |
| `make status` | Comprueba estado y *healthcheck* del contenedor. |
| `make logs` | Muestra los logs en tiempo real. |
| `make console` | Abre consola RCON interna segura (`scripts/console.sh`). |
| `make backup` | Ejecuta copia de seguridad (`scripts/backup.sh`). |
| `make whitelist` | Recarga la lista blanca (`scripts/reload-whitelist.sh`). |

También están disponibles todos los scripts individuales en `scripts/` y la unidad `services/minecraft-server.service` para arranque automático con `systemd`.

---

## Licencia

Distribuido bajo licencia [MIT](LICENSE).
