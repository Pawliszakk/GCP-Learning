# Jaeger

## Install
```bash
kubectl apply -f k8s/tracing/00_ns.yaml -f k8s/tracing/secret.yaml
```

```bash
helm repo add jaegertracing https://jaegertracing.github.io/helm-charts

helm upgrade --install jaeger jaegertracing/jaeger --version 4.21.0 -n tracing -f k8s/tracing/values.yaml
```
