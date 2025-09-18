#!/bin/bash

# =======================
# VALIDACIÓN DE ARGUMENTO
# =======================

if [ -z "$1" ]; then
  echo "Uso: $0 <nombre_del_repositorio>"
  exit 1
fi

REPO_NAME="$1"
CONTAINER_NAME="${REPO_NAME}_container"
IMAGE_NAME="${REPO_NAME}_image"
REPO_DIR="/var/www/$REPO_NAME"
BARE_REPO_DIR="/var/repos/$REPO_NAME.git"
HOOK_PATH="$BARE_REPO_DIR/hooks/post-receive"

# =======================
# DETENER Y ELIMINAR CONTENEDOR
# =======================

if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo "Deteniendo y eliminando contenedor Docker: $CONTAINER_NAME"
  docker stop "$CONTAINER_NAME"
  docker rm "$CONTAINER_NAME"
fi

# =======================
# ELIMINAR IMAGEN DOCKER
# =======================

if docker images -q "$IMAGE_NAME" > /dev/null; then
  echo "Eliminando imagen Docker: $IMAGE_NAME"
  docker rmi "$IMAGE_NAME"
fi

# =======================
# ELIMINAR DIRECTORIOS
# =======================

if [ -d "$REPO_DIR" ]; then
  echo "Eliminando directorio de trabajo: $REPO_DIR"
  rm -rf "$REPO_DIR"
fi

if [ -d "$BARE_REPO_DIR" ]; then
  echo "Eliminando repositorio bare: $BARE_REPO_DIR"
  rm -rf "$BARE_REPO_DIR"
fi

# =======================
# REVERTIR safe.directory
# =======================

echo "Revirtiendo configuración safe.directory de Git"
git config --global --unset-all safe.directory "$BARE_REPO_DIR" 2>/dev/null

echo "Reversión completada para el repositorio '$REPO_NAME'."