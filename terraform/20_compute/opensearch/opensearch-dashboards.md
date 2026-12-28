```bash
cat > /etc/sysctl.d/99-opensearch-dashboards.conf <<'EOF'
net.ipv4.ip_forward=1
EOF
sysctl --system
```
```bash
cat > /etc/containers/systemd/opensearch-dashboards.container << 'EOF'
[Unit]
Description=OpenSearch Dashboards
Wants=network-online.target
After=network-online.target

[Container]
ContainerName=opensearch-dashboards
Image=docker.io/opensearchproject/opensearch-dashboards:3.10.0
Environment='OPENSEARCH_HOSTS=["https://10.10.0.20:9200"]'
PublishPort=5601:5601

[Service]
Restart=always
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl start opensearch-dashboards
systemctl status opensearch-dashboards
```