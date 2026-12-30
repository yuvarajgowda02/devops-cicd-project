
#!/bin/bash

set -euo pipefail

IMAGE="${1:?Docker image required}"
REGION="${2:?AWS region required}"

REGISTRY="${IMAGE%%/*}"
CONTAINER_NAME="devops-app"
BACKUP_NAME="devops-app-previous"

echo "Authenticating with Amazon ECR..."

aws ecr get-login-password --region "$REGION" |
    docker login \
        --username AWS \
        --password-stdin "$REGISTRY"

echo "Pulling new Docker image..."

docker pull "$IMAGE"

# Remove an older backup container
docker rm -f "$BACKUP_NAME" 2>/dev/null || true

# Preserve the current deployment
if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    docker stop "$CONTAINER_NAME"
    docker rename "$CONTAINER_NAME" "$BACKUP_NAME"
fi

rollback() {
    echo "Deployment failed. Restoring previous container."

    docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

    if docker container inspect "$BACKUP_NAME" >/dev/null 2>&1; then
        docker rename "$BACKUP_NAME" "$CONTAINER_NAME"
        docker start "$CONTAINER_NAME"
    fi
}

echo "Starting new application container..."

if ! docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    -p 127.0.0.1:8000:8000 \
    -e APP_ENV=production \
    -e APP_VERSION="${IMAGE##*:}" \
    "$IMAGE"; then

    rollback
    exit 1
fi

echo "Checking application health..."

for attempt in {1..15}; do
    if curl --fail --silent http://127.0.0.1:8000/health; then
        echo "Deployment successful!"
        docker logout "$REGISTRY"
        exit 0
    fi

    sleep 2
done

rollback
exit 1
