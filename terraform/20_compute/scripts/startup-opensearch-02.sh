#!/bin/bash
# Startup script for Ubuntu: OpenSearch node prod-ubuntu-waw-02 (10.10.0.20, europe-central2-b) + Fluent Bit as quadlets.
# Runs on every boot, so every step must be safe to repeat.
set -euo pipefail

# --- podman ---
if ! command -v podman >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y podman
fi

# --- kernel ---
cat > /etc/sysctl.d/99-opensearch.conf <<'EOF'
vm.max_map_count=262144
net.ipv4.ip_forward=1
EOF
sysctl --system

# --- directories ---
mkdir -p /srv/opensearch/data && chown 1000:1000 /srv/opensearch/data
mkdir -p /etc/containers/systemd /etc/fluent-bit /var/lib/fluent-bit

# --- OpenSearch ---
cat > /etc/containers/systemd/opensearch.network <<'EOF'
[Network]
EOF

cat > /etc/containers/systemd/opensearch.container <<'EOF'
[Unit]
Description=OpenSearch
Wants=network-online.target
After=network-online.target

[Container]
ContainerName=opensearch
HostName=prod-ubuntu-waw-02
Image=docker.io/opensearchproject/opensearch:3.10.1
Network=opensearch.network

# cluster
Environment=cluster.name=lab-opensearch
Environment=node.name=prod-ubuntu-waw-02
Environment=network.publish_host=10.10.0.20
Environment=discovery.seed_hosts=10.10.0.20,10.10.0.30,10.10.0.40
# used only when this node has empty data (first cluster bootstrap), ignored otherwise
Environment=cluster.initial_cluster_manager_nodes=prod-ubuntu-waw-02
# zone awareness
Environment=node.attr.zone=europe-central2-b
Environment=cluster.routing.allocation.awareness.attributes=zone

Environment="OPENSEARCH_JAVA_OPTS=-Xms4g -Xmx4g"
Environment="OPENSEARCH_INITIAL_ADMIN_PASSWORD=ExamplePassword123!@#"
Volume=/srv/opensearch/data:/usr/share/opensearch/data
PublishPort=9200:9200
PublishPort=9300:9300
Ulimit=nofile=65536:65536

[Service]
Restart=always
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

# --- Fluent Bit ---
cat > /etc/fluent-bit/fluent-bit.conf <<'EOF'
[SERVICE]
    Flush             5

[INPUT]
    Name              systemd
    Tag               journal
    Path              /var/log/journal
    DB                /var/lib/fluent-bit/journal.db
    Read_From_Tail    On
    Strip_Underscores On

[OUTPUT]
    Name              opensearch
    Match             *
    Host              opensearch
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

cat > /etc/containers/systemd/fluent-bit.container <<'EOF'
[Unit]
Description=Fluent Bit
Wants=opensearch.service
After=opensearch.service

[Container]
ContainerName=fluent-bit
Image=docker.io/fluent/fluent-bit:5.2.2
Network=opensearch.network
Entrypoint=/fluent-bit/bin/fluent-bit
Exec=-c /fluent-bit/etc/fluent-bit.conf
Volume=/etc/fluent-bit/fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro
Volume=/var/log/journal:/var/log/journal:ro
Volume=/etc/machine-id:/etc/machine-id:ro
Volume=/var/lib/fluent-bit:/var/lib/fluent-bit

[Service]
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# restart, not start: picks up changes if the old units are already running
systemctl daemon-reload
systemctl restart opensearch.service
systemctl restart fluent-bit.service
