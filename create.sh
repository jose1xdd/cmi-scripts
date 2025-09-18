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

# =======================
# CREACIÓN DE DIRECTORIOS
# =======================

mkdir -p "$REPO_DIR"
mkdir -p /var/repos && cd /var/repos

mkdir -p "$BARE_REPO_DIR" && cd "$BARE_REPO_DIR"
git init --bare

# =======================
# CREAR HOOK post-receive
# =======================

HOOK_PATH="$BARE_REPO_DIR/hooks/post-receive"

cat <<EOF > "$HOOK_PATH"
#!/bin/bash

echo "Fecha y hora de ejecución: \$(date)"
echo "Directorio actual: \$(pwd)"

repo_path="$REPO_DIR"
dir_path="$BARE_REPO_DIR"

if [ -d "\$repo_path" ]; then
    sudo chown -R :gitUsers "\$repo_path"
    sudo chmod -R 770 "\$repo_path"
    sudo chown -R :gitUsers "\$dir_path"
    echo "Permisos concedidos a gitUsers en \$repo_path."
else
    echo "La carpeta del repositorio no existe o no es un directorio."
fi

git --work-tree=\$repo_path --git-dir=\$dir_path checkout -f

cd \$repo_path

# Leer puerto desde el archivo deploy-details.json
PORT=\$(jq -r '.port' deploy-details.json)

# Leer variables de entorno desde el objeto environments
ENV_VARS=\$(jq -r '.environments | to_entries[] | "\(.key)=\(.value)"' deploy-details.json)

if [ -z "\$PORT" ]; then
  echo "Error: No se pudo leer el puerto desde deploy-details.json"
  exit 1
fi

# Verificar si el puerto está en uso
if lsof -i :\$PORT > /dev/null; then
  echo "Error: El puerto \$PORT ya está en uso por otra aplicación."
  exit 1
fi

container_name="$CONTAINER_NAME"

if [ \$(docker ps -q -f name=\$container_name) ]; then
    echo "Deteniendo contenedor existente: \$container_name"
    docker stop \$container_name
    docker rm \$container_name
else
    echo "No se encontró ningún contenedor en ejecución con el nombre \$container_name."
fi

echo "Iniciando nuevo contenedor Docker..."

# Construcción de la imagen
docker build -t $IMAGE_NAME .

# Crear archivo .env con las variables de entorno
ENV_FILE=".env"
echo "Generando archivo .env..."
echo "\$ENV_VARS" > \$ENV_FILE

# Eliminar contenedor si existe (en ejecución o detenido)
existing_container_id=\$(docker ps -a -q -f name="^/\$container_name\$")

if [ ! -z "\$existing_container_id" ]; then
  echo "Eliminando contenedor existente: \$container_name"
  docker stop \$container_name 2>/dev/null || true
  docker rm \$container_name
else
  echo "No se encontró ningún contenedor existente con el nombre \$container_name."
fi

# Ejecutar el contenedor con reinicio automático
docker run --env-file \$ENV_FILE -d -p \$PORT:\$PORT --restart always --name \$container_name $IMAGE_NAME

echo "Contenedor Docker iniciado con éxito en el puerto \$PORT."
# Crear red si no existe
if ! docker network ls | grep -q "microservicios_net"; then
  echo "Creando red Docker 'microservicios_net'..."
  docker network create microservicios_net
fi

# Conectar el contenedor a la red
echo "Conectando contenedor a la red microservicios_net..."
docker network connect microservicios_net \$container_name

echo "Contenedor Docker iniciado con éxito en el puerto \$PORT y conectado a la red microservicios_net."
EOF

chmod +x "$HOOK_PATH"

# =======================
# PERMISOS FINALES
# =======================

if [ -d "$REPO_DIR" ]; then
    sudo chown -R :gitUsers "$REPO_DIR"
    sudo chmod -R 770 "$REPO_DIR"
    sudo chown -R :gitUsers "$BARE_REPO_DIR"
    echo "Permisos concedidos a gitUsers en $REPO_DIR."
else
    echo "La carpeta del repositorio no existe o no es un directorio."
fi

# =======================
# PERMISOS PROPIETARIO FINAL
# =======================

sudo chown -R despliegue:despliegue "$BARE_REPO_DIR"
sudo chmod -R u+rwX "$BARE_REPO_DIR"

# =======================
# CONFIGURACIÓN safe.directory
# =======================

git config --global --add safe.directory "$BARE_REPO_DIR"

# =======================
# CONFIGURAR HEAD
# =======================
git symbolic-ref HEAD refs/heads/master