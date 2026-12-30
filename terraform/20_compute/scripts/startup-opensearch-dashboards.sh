#!/bin/bash
# Startup script for Rocky Linux: podman + httpd as quadlet.
# Runs on every boot, so every step must be safe to repeat.
set -euo pipefail

# --- podman ---
if ! command -v podman >/dev/null 2>&1; then
  dnf install -y podman
fi

mkdir -p /etc/containers/systemd

cat > /etc/sysctl.d/99-opensearch-dashboards.conf <<'EOF'
net.ipv4.ip_forward=1
EOF
sysctl --system


cat > /etc/containers/systemd/opensearch-dashboards.container << 'EOF'
[Unit]
Description=OpenSearch Dashboards
Wants=network-online.target
After=network-online.target

[Container]
ContainerName=opensearch-dashboards
Image=docker.io/opensearchproject/opensearch-dashboards:3.10.0
Environment='OPENSEARCH_HOSTS=["https://10.10.0.20:9200","https://10.10.0.30:9200","https://10.10.0.40:9200"]'
PublishPort=5601:5601

[Service]
Restart=always
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl start opensearch-dashboards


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
Volume=/run/log/journal:/run/log/journal:ro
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
    Path              /run/log/journal
    Read_From_Tail    On
    DB                /var/lib/fluent-bit/journal.db
    Strip_Underscores On

[OUTPUT]
    Name              opensearch
    Match             *
    Host              10.10.0.20
    Port              9200
    HTTP_User         admin
    HTTP_Passwd       ExamplePassword123!@#
    tls               On
    tls.verify        Off
    Logstash_Format   On
    Logstash_Prefix   rocky-logs
    Suppress_Type_Name On
EOF
chmod 600 /etc/fluent-bit/fluent-bit.conf
systemctl daemon-reload
systemctl start fluent-bit
logger "Test From Rocky"
