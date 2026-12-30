#!/bin/bash
set -euxo pipefail

apt-get update

apt-get install -y \
    docker.io \
    nginx \
    curl \
    unzip

systemctl enable --now docker
systemctl enable --now nginx

usermod -aG docker ubuntu

curl -fsSL \
    https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip \
    -o /tmp/awscliv2.zip

unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install