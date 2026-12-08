# Leaf ERP (ERPNext v12) - Instalación Local con Docker

Configuración lista para construir y levantar **Leaf ERP (v12)** en Docker Desktop (compatible con Apple Silicon / `linux/amd64`) usando los repositorios de `Grintsys`:

- **Frappe:** `https://github.com/Grintsys/frappe` (`version-12`)
- **ERPNext:** `https://github.com/Grintsys/erpnext` (`v12`)
- **Leaf Develop:** `https://github.com/Grintsys/leaf_develop` (`master`)

## Requisitos previos
- Docker Desktop instalado y en ejecución.

## Instalación rápida (desde cero)

```bash
# 1. Copiar variables de entorno
cp env-leaf .env

# 2. Construir imágenes (linux/amd64) y levantar contenedores
docker compose -f docker-compose.leaf.yml up -d --build
```

El contenedor `site-creator` creará automáticamente el sitio `leaf.localhost` instalando `frappe`, `leaf_develop` y `erpnext` (en ese orden, ya que `Sales Invoice` en `Grintsys/erpnext` referencia el DocType `Patient Statement` de `leaf_develop`).

Puedes seguir el progreso de creación del sitio con:

```bash
docker compose -f docker-compose.leaf.yml logs -f site-creator
```

Al finalizar, abre http://localhost:8080 (usuario `Administrator`, contraseña `admin`).

## Comandos del día a día

```bash
# Ver estado de contenedores
docker compose -f docker-compose.leaf.yml ps

# Detener conservando datos
docker compose -f docker-compose.leaf.yml stop

# Volver a iniciar
docker compose -f docker-compose.leaf.yml start
```

> **Nota:** No uses `docker compose down -v` si quieres conservar tu base de datos, ya que `-v` elimina los volúmenes persistentes.

## Restaurar un respaldo `.sql`

```bash
# 1. Consultar el nombre de la base de datos del sitio
DB_NAME=$(docker compose -f docker-compose.leaf.yml exec -T erpnext-python \
  python -c "import json; print(json.load(open('leaf.localhost/site_config.json'))['db_name'])")

# 2. Copiar el respaldo al contenedor de MariaDB e importarlo
docker cp /ruta/al/respaldo.sql frappe_docker-mariadb-1:/tmp/restore.sql
docker compose -f docker-compose.leaf.yml exec -T mariadb bash -c \
  "mysql -uroot -padmin -e 'DROP DATABASE IF EXISTS \`${DB_NAME}\`; CREATE DATABASE \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO \`${DB_NAME}\`@\"%\"; FLUSH PRIVILEGES;' && mysql -uroot -padmin ${DB_NAME} < /tmp/restore.sql && rm -f /tmp/restore.sql"

# 3. Migrar, limpiar caché y reiniciar servicios
docker compose -f docker-compose.leaf.yml exec -T -u frappe erpnext-python bash -c \
  ". /home/frappe/frappe-bench/env/bin/activate && python /home/frappe/frappe-bench/commands/migrate.py"
docker compose -f docker-compose.leaf.yml restart erpnext-python erpnext-worker-default erpnext-worker-short erpnext-worker-long erpnext-schedule erpnext-nginx
```
