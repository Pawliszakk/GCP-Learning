# Mapowanie GCP → AWS

## Usługi

| GCP | AWS | Na co uważać |
|---|---|---|
| Project / Folder / Organization | Account / OU / Organizations | Projekt jest tańszy i lżejszy niż konto AWS, więc dzieli się je mocniej |
| Service Account + impersonation | IAM role (assume role) | `gcloud ... --impersonate-service-account=` |
| Workload Identity (GKE) | IRSA / EKS Pod Identity | KSA → GSA |
| Workload Identity Federation | OIDC provider dla CI | |
| VPC (globalny), subnety regionalne | VPC (regionalny) | Największa różnica, patrz niżej |
| Cloud NAT | NAT Gateway | Działa na Cloud Routerze, nie siedzi w subnecie |
| VPC firewall rules (tagi/SA) | Security Groups / NACL | Reguły są na poziomie VPC, nie przy instancji |
| Shared VPC / NCC | Transit GW / RAM shared subnets | |
| Global HTTPS LB / regional LB | ALB / NLB | Jedno anycast IP dla całego świata |
| Cloud Armor | WAF / Shield | |
| Compute Engine / MIG | EC2 / ASG | |
| Spot VM | Spot | |
| GKE | EKS | Control plane w darmowym limicie (1 zonal) |
| Artifact Registry | ECR | |
| Cloud Run (functions) | Lambda / Fargate | Cloud Run to kontener, bliżej Fargate |
| Cloud SQL | RDS | Private IP przez PSA |
| AlloyDB / Spanner | Aurora | |
| Cloud Storage | S3 | |
| Pub/Sub | SQS / SNS | Jedna usługa na oba wzorce |
| Secret Manager | Secrets Manager | |
| Cloud KMS | KMS | |
| Cloud Monitoring / Logging | CloudWatch (metryki/logi) | |
| Cloud Audit Logs | CloudTrail | |
| Cloud DNS | Route 53 | |

## 5 różnic, które trzeba wbić do głowy

1. **VPC jest globalny.** Jedna sieć obejmuje wszystkie regiony, a subnet jest regionalny. Zapomnij o myśleniu w AZ-subnetach.
2. **Uprawnienia przypinasz do zasobów.** Polityki IAM nadajesz na org/folder/projekt/zasób i one się dziedziczą. Nie ma JSON-owych policy przypiętych do użytkownika.
3. **Service Account to tożsamość i jednocześnie zasób.** Możesz komuś dać uprawnienie do używania SA (`roles/iam.serviceAccountUser`). To częsta dziura bezpieczeństwa.
4. **API trzeba włączać per projekt** (`gcloud services enable ...`). Pierwszy błąd w każdym Terraformie.
5. **Firewall działa po tagach i SA**, a nie po security groupach.
