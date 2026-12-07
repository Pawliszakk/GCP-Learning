#!/bin/bash
# Startup script for Ubuntu: podman + httpd as quadlet.
# Runs on every boot, so every step must be safe to repeat.
set -euo pipefail

# --- podman ---
if ! command -v podman >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y podman
fi

# --- index.html: hostname + internal IP from metadata server ---
IP=$(curl -sf -H "Metadata-Flavor: Google" \
  http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/0/ip)

mkdir -p /srv/httpd
cat > /srv/httpd/index.html <<EOF
<h1>Hello from $(hostname) IP: ${IP}</h1>
EOF

# --- quadlet ---
mkdir -p /etc/containers/systemd
cat > /etc/containers/systemd/httpd.container <<'EOF'
[Unit]
Description=httpd container (quadlet)
Wants=network-online.target
After=network-online.target

[Container]
Image=docker.io/library/httpd:2.4
ContainerName=httpd
PublishPort=80:80
Volume=/srv/httpd:/usr/local/apache2/htdocs:ro

[Service]
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl start httpd.service
