FROM jenkins/jenkins:lts

USER root

# Устанавливаем Docker CLI и curl
RUN apt-get update && \
    apt-get install -y docker.io curl && \
    apt-get clean

# Устанавливаем Docker Compose v2 plugin
RUN mkdir -p /usr/local/lib/docker/cli-plugins && \
    curl -SL https://github.com/docker/compose/releases/download/v2.40.3/docker-compose-linux-aarch64 \
    -o /usr/local/lib/docker/cli-plugins/docker-compose && \
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Настраиваем права на docker.sock
RUN groupmod -g 125 docker && \
    usermod -aG docker jenkins

# Устанавливаем Docker Buildx plugin
RUN mkdir -p /usr/local/lib/docker/cli-plugins && \
    curl -SL https://github.com/docker/buildx/releases/download/v0.19.3/buildx-v0.19.3.linux-arm64 \
    -o /usr/local/lib/docker/cli-plugins/docker-buildx && \
    chmod +x /usr/local/lib/docker/cli-plugins/docker-buildx

USER jenkins