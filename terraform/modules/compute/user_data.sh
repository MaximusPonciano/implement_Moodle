#!/bin/bash
set -euo pipefail

# =============================================================================
# Bootstrap da instancia EC2 (Amazon Linux 2023) — Moodle 4.1 + Docker Compose
# TODO: (Opcional) Migrar para imagem pre-construida no Amazon ECR para acelerar o boot.
# =============================================================================

exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "[1/6] Configurando swap de 2 GB para evitar OOM durante build em t3.micro..."
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=128M count=16
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo "/swapfile swap swap defaults 0 0" >> /etc/fstab
fi

echo "[2/6] Instalando Docker Engine e utilitarios via dnf..."
dnf update -y
dnf install -y docker git curl-minimal

echo "[3/6] Habilitando servico Docker e instalando Docker Compose v2 plugin..."
systemctl enable --now docker
usermod -aG docker ec2-user

mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
docker compose version

echo "[4/6] Preparando /opt/moodle com Dockerfile, docker-compose.yml e .env (RDS)..."
mkdir -p /opt/moodle
cd /opt/moodle

cat <<'DOCKERFILE_EOF' > /opt/moodle/Dockerfile
FROM php:8.1-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
    pkg-config \
    libonig-dev \
    libzip-dev \
    libicu-dev \
    libpq-dev \
    libpng-dev \
    libjpeg-dev \
    libsodium-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    curl \
    unzip \
    git \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure gd --with-jpeg \
    && docker-php-ext-install \
      mbstring \
      curl \
      zip \
      simplexml \
      intl \
      pdo_pgsql \
      pgsql \
      gd \
      opcache \
      sodium

RUN { \
    echo 'opcache.enable=1'; \
    echo 'opcache.memory_consumption=256'; \
    echo 'opcache.interned_strings_buffer=16'; \
    echo 'opcache.max_accelerated_files=10000'; \
    echo 'opcache.revalidate_freq=60'; \
    echo 'opcache.use_cwd=1'; \
} > /usr/local/etc/php/conf.d/opcache-recommended.ini

RUN { \
    echo 'max_input_vars=5000'; \
    echo 'post_max_size=128M'; \
    echo 'upload_max_filesize=128M'; \
    echo 'memory_limit=256M'; \
    echo 'max_execution_time=300'; \
} > /usr/local/etc/php/conf.d/moodle-recommended.ini

RUN curl -fsSL --retry 3 \
    "https://download.moodle.org/download.php/direct/stable401/moodle-latest-401.tgz" \
    -o /tmp/moodle.tgz \
    && tar -xzf /tmp/moodle.tgz -C /tmp \
    && cp -r /tmp/moodle/. /var/www/html/ \
    && rm -rf /tmp/moodle.tgz /tmp/moodle \
    && chown -R www-data:www-data /var/www/html \
    && mkdir -p /var/moodledata \
    && chown -R www-data:www-data /var/moodledata \
    && chmod 0770 /var/moodledata \
    && ln -s /var/moodledata /var/www/moodledata \
    && a2enmod rewrite

EXPOSE 80
DOCKERFILE_EOF

cat <<'COMPOSE_EOF' > /opt/moodle/docker-compose.yml
services:
  moodle:
    image: moodle-app:latest
    restart: unless-stopped
    ports:
      - "80:80"
    env_file:
      - .env
    volumes:
      - moodle_data:/var/www/html
      - moodle_www:/var/moodledata

volumes:
  moodle_data:
  moodle_www:
COMPOSE_EOF

cat <<ENV_EOF > /opt/moodle/.env
MOODLE_DATABASE_TYPE=pgsql
MOODLE_DATABASE_HOST=${db_host}
MOODLE_DATABASE_PORT_NUMBER=${db_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD=${db_password}
ENV_EOF
chmod 600 /opt/moodle/.env

echo "[5/6] Construindo imagem Moodle e subindo Docker Compose na porta 80..."
DOCKER_BUILDKIT=0 docker build -t moodle-app:latest /opt/moodle
docker compose up -d

echo "[6/6] Bootstrap concluido com sucesso!"
docker compose ps
