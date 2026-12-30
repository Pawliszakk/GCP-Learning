# Jaeger

## Install
```bash
read -rs PASS && kubectl -n tracing create secret generic opensearch-creds --from-literal=password="$PASS"; unset PASS
```

```bash
helm repo add jaegertracing https://jaegertracing.github.io/helm-charts

helm upgrade --install jaeger jaegertracing/jaeger --version 4.21.0 -n tracing -f k8s/tracing/values.yaml
```
