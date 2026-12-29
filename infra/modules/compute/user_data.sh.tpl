#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y docker awscli
systemctl enable --now docker

cat <<'EOF' > /usr/local/bin/run-webapp.sh
#!/bin/bash
set -euo pipefail
AWS_REGION="${aws_region}"
ECR_REPO="${ecr_repo_url}"
IMAGE_TAG="${image_tag}"
APP_PORT="${app_port}"
LOG_GROUP="${log_group_name}"
REGISTRY="$${ECR_REPO%%/*}"

aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker pull "$ECR_REPO:$IMAGE_TAG"
docker rm -f webapp >/dev/null 2>&1 || true

exec docker run --rm --name webapp \
  -p "$APP_PORT:$APP_PORT" \
  -e PORT="$APP_PORT" \
  -e NODE_ENV="${environment}" \
  -e APP_VERSION="$IMAGE_TAG" \
  --log-driver=awslogs \
  --log-opt awslogs-region="$AWS_REGION" \
  --log-opt awslogs-group="$LOG_GROUP" \
  --log-opt awslogs-stream="webapp-$(hostname)" \
  "$ECR_REPO:$IMAGE_TAG"
EOF

chmod +x /usr/local/bin/run-webapp.sh

cat <<'EOF' > /etc/systemd/system/webapp.service
[Unit]
Description=Portfolio Web App Container
After=docker.service network-online.target
Requires=docker.service

[Service]
Type=simple
ExecStart=/usr/local/bin/run-webapp.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now webapp.service
