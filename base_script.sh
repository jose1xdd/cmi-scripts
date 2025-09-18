#!/bin/bash
# =======================
# PREPARACIÓN DEL SISTEMA
# =======================

# 1. Actualizar sistema
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get install -y git jq lsof ca-certificates curl gnupg

# 2. Eliminar versiones antiguas de Docker
for pkg in docker.io docker-doc docker-compose podman-docker containerd runc; do 
    sudo apt-get remove -y $pkg
done

# 3. Dependencias necesarias
sudo apt-get install -y git jq lsof ca-certificates curl gnupg

# 4. Clave GPG oficial de Docker
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 5. Repositorio oficial de Docker
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 6. Instalar Docker Engine + plugins
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 7. Habilitar y arrancar Docker
sudo systemctl enable docker
sudo systemctl start docker

# 8. Crear grupo gitUsers si no existe
if ! getent group gitUsers > /dev/null; then
    sudo groupadd gitUsers
    echo "Grupo 'gitUsers' creado."
else
    echo "Grupo 'gitUsers' ya existe."
fi

# 9. Crear usuario despliegue si no existe
if ! id "despliegue" &>/dev/null; then
    sudo useradd -m -s /bin/bash despliegue
    echo "Usuario 'despliegue' creado (deberás asignar contraseña con 'sudo passwd despliegue')."
else
    echo "Usuario 'despliegue' ya existe."
fi

# 10. Dar permisos de Docker al usuario despliegue
sudo usermod -aG docker despliegue
sudo usermod -aG gitUsers despliegue

# 11. Crear carpetas base
sudo mkdir -p /var/www
sudo mkdir -p /var/repos
sudo chown -R despliegue:gitUsers /var/www /var/repos
sudo chmod -R 770 /var/www /var/repos


echo "===================================="
echo "✅ Preparación completada."
echo "Recuerda: reinicia sesión o haz 'newgrp docker' para que los permisos de Docker se apliquen."

# =======================
# CREACIÓN DE MYSQL
# =======================

MYSQL_CONTAINER="mysql_container"
MYSQL_ROOT_PASSWORD="root"
MYSQL_DATABASE="ComunidadQuillancinga"
MYSQL_USER="apiuser"
MYSQL_PASSWORD="apipassword"

# Crear red si no existe
if ! docker network ls | grep -q "microservicios_net"; then
  echo "Creando red Docker 'microservicios_net'..."
  docker network create microservicios_net
fi

# Eliminar contenedor MySQL previo si existe
if [ $(docker ps -a -q -f name="^/${MYSQL_CONTAINER}$") ]; then
  echo "Eliminando contenedor existente: $MYSQL_CONTAINER"
  docker stop $MYSQL_CONTAINER 2>/dev/null || true
  docker rm $MYSQL_CONTAINER
fi

# Crear contenedor MySQL con reinicio automático
echo "Creando contenedor MySQL '$MYSQL_CONTAINER'..."
docker run -d \
  --name $MYSQL_CONTAINER \
  --restart always \
  --network microservicios_net \
  -e MYSQL_ROOT_PASSWORD=$MYSQL_ROOT_PASSWORD \
  -e MYSQL_DATABASE=$MYSQL_DATABASE \
  -e MYSQL_USER=$MYSQL_USER \
  -e MYSQL_PASSWORD=$MYSQL_PASSWORD \
  -p 3306:3306 \
  mysql:8.0