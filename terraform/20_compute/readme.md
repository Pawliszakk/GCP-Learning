# Certificate for ALB

```bash
mkdir -p certs && openssl req -x509 -newkey rsa:2048 -nodes -days 365 -keyout certs/os.key -out certs/os.crt -subj "/CN=10.10.0.100" -addext "subjectAltName=IP:10.10.0.100"
```
