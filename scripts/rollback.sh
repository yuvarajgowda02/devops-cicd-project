#!/bin/bash

set -euo pipefail

if ! docker container inspect devops-app-previous >/dev/null 2>&1; then
    echo "No previous deployment available."
    exit 1
fi

docker rm -f devops-app

docker rename devops-app-previous devops-app

docker start devops-app

curl --fail --retry 5 \
    --retry-delay 2 \
    http://localhost:8000/health

echo "Rollback completed."