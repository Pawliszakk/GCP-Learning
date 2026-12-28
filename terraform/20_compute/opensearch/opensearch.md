```bash
cat > /etc/sysctl.d/99-opensearch.conf <<'EOF'
vm.max_map_count=262144
net.ipv4.ip_forward=1
EOF
sysctl --system
```


```bash
mkdir -p /srv/opensearch/data && chown 1000:1000 /srv/opensearch/data
```


```bash
read -rs PASS && printf '%s' "$PASS" | podman secret create opensearch-admin-pass - && unset PASS
```

```bash
cat > /etc/containers/systemd/opensearch.network << 'EOF'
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
Environment=discovery.type=single-node
Environment=cluster.name=lab-opensearch
Environment="OPENSEARCH_JAVA_OPTS=-Xms4g -Xmx4g"
Secret=opensearch-admin-pass,type=env,target=OPENSEARCH_INITIAL_ADMIN_PASSWORD
Volume=/srv/opensearch/data:/usr/share/opensearch/data
PublishPort=9200:9200
Ulimit=nofile=65536:65536

[Service]
Restart=always
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl start opensearch
```

```bash
mkdir -p /etc/fluent-bit /var/lib/fluent-bit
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
    HTTP_Passwd       TWOJE_HASLO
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
systemctl daemon-reload
systemctl start fluent-bit
journalctl -u fluent-bit -f
```