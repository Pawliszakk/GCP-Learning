```bash
echo 'vm.max_map_count=262144' > /etc/sysctl.d/99-opensearch.conf && sysctl --system
```


```bash
mkdir -p /srv/opensearch/data && chown 1000:1000 /srv/opensearch/data
```


```bash
read -rs PASS && printf '%s' "$PASS" | podman secret create opensearch-admin-pass - && unset PASS
```