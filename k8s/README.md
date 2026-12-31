# Odtworzenie klastra (z katalogu głównego repo)

```bash
kubectl apply -f k8s/backend -f k8s/frontend -f k8s/hotrod
```

```bash
kubectl apply -f k8s/logging/00-namespace.yaml -f k8s/logging/secret.yaml
```

```bash
kubectl apply -f k8s/tracing/00_ns.yaml -f k8s/tracing/secret.yaml
```

```bash
helm repo add fluent https://fluent.github.io/helm-charts
helm repo add jaegertracing https://jaegertracing.github.io/helm-charts
helm repo update
```

```bash
helm upgrade --install fluent-bit fluent/fluent-bit --version 0.59.1 -n logging -f k8s/logging/values.yaml
```

```bash
helm upgrade --install jaeger jaegertracing/jaeger --version 4.21.0 -n tracing -f k8s/tracing/values.yaml
```
