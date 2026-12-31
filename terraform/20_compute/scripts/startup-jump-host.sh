#!/bin/bash
# Startup script for the jump host: sshd on 2004 + Fluent Bit as quadlet.
# Runs on every boot, so every step must be safe to repeat.
set -euo pipefail

# --- sshd on 2004 (Ubuntu uses socket activation, so reload and restart ssh.socket) ---
echo "Port 2004" > /etc/ssh/sshd_config.d/10-port.conf
systemctl daemon-reload
systemctl restart ssh.socket

if ! command -v podman >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y podman
fi

mkdir -p /etc/containers/systemd

cat > /etc/containers/systemd/fluent-bit.container <<'EOF'
[Unit]
Description=Fluent Bit
Wants=network-online.target
After=network-online.target

[Container]
ContainerName=fluent-bit
Image=docker.io/fluent/fluent-bit:5.2.2
Entrypoint=/fluent-bit/bin/fluent-bit
Exec=-c /fluent-bit/etc/fluent-bit.conf
Volume=/etc/fluent-bit/fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro
Volume=/var/lib/fluent-bit:/var/lib/fluent-bit
Volume=/var/log/journal:/var/log/journal:ro
Volume=/etc/machine-id:/etc/machine-id:ro
SecurityLabelDisable=true

[Service]
Restart=always

[Install]
WantedBy=multi-user.target
EOF


mkdir -p /etc/fluent-bit
mkdir -p /etc/fluent-bit /var/lib/fluent-bit
cat > /etc/fluent-bit/fluent-bit.conf <<'EOF'
[SERVICE]
    Flush             5

[INPUT]
    Name              systemd
    Tag               journal
    Path              /var/log/journal
    Read_From_Tail    On
    DB                /var/lib/fluent-bit/journal.db
    Strip_Underscores On

[OUTPUT]
    Name              opensearch
    Match             *
    Host              10.10.0.100
    Port              9200
    HTTP_User         admin
    HTTP_Passwd       ExamplePassword123!@#
    tls               On
    tls.verify        Off
    Logstash_Format   On
    Logstash_Prefix   ubuntu-logs
    Suppress_Type_Name On
EOF
chmod 600 /etc/fluent-bit/fluent-bit.conf
systemctl daemon-reload
systemctl restart fluent-bit
logger "Test From jump host"
