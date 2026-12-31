# Fluent Bit → OpenSearch (Helm)

```bash
helm repo add fluent https://fluent.github.io/helm-charts
helm repo update fluent
```

```bash
kubectl apply -f k8s/logging/00-namespace.yaml -f k8s/logging/secret.yaml
```

```bash
helm upgrade --install fluent-bit fluent/fluent-bit --version 0.59.1 -n logging -f k8s/logging/values.yaml
```

```bash
kubectl -n logging rollout status ds/fluent-bit
kubectl -n logging logs ds/fluent-bit -f
```

```bash
helm -n logging uninstall fluent-bit
```
