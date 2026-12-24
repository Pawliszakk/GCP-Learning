# Roadmapa nauki GCP (z perspektywy AWS)

4–5 tygodni. Każdy etap kończysz kawałkiem infry w Terraformie, a nowe usługi od razu tłumaczysz na odpowiedniki z AWS (patrz [gcp-aws-map.md](gcp-aws-map.md)).

![Roadmapa GCP](assets/learn-roadmap.svg)

## Etapy

| Tydzień | Temat | Usługi | Efekt w Terraformie | AWS ≈ |
|---|---|---|---|---|
| 1 | Fundamenty | Organization / Folder / Project, IAM, Service Accounts, impersonation, billing | Projekt, remote state w GCS, włączanie API, SA + bindingi IAM | Organizations, IAM roles, assume role |
| 2 | Sieć | VPC, subnety, firewall rules, Cloud Router, Cloud NAT, Private Google Access, LB, Cloud DNS | VPC + subnety + NAT + firewall, VM bez publicznego IP | VPC, NAT GW, SG/NACL, ALB/NLB, Route 53 |
| 3 | Compute i kontenery | Compute Engine, MIG, Spot VM, Artifact Registry, Cloud Run, GKE, Workload Identity | Cloud Run za LB + GKE z Workload Identity | EC2/ASG, ECR, Fargate/Lambda, EKS + IRSA |
| 4 | Dane i sekrety | Cloud SQL (PSA), Cloud Storage, Pub/Sub, Secret Manager, Cloud KMS, Cloud Armor | Cloud SQL + Cloud Run czytający sekret, bucket z CMEK | RDS, S3, SQS/SNS, Secrets Manager, KMS, WAF |
| 5 | Ops, CI/CD, capstone | Cloud Monitoring/Logging, Audit Logs, Workload Identity Federation | Pipeline GitHub Actions (plan/apply) bez kluczy SA, alerty, dashboard; całość od zera | CloudWatch, CloudTrail, OIDC provider |

## Metoda na każdy etap

1. Najpierw klikasz w konsoli, żeby zobaczyć, jakie są opcje.
2. Potem piszesz to samo w Terraformie.
3. Na koniec `destroy` i odtworzenie od zera.
4. Notatka w formacie: „to samo w AWS było tak, tu jest inaczej, bo…”. Właśnie tak zapytają cię na rozmowie, skoro masz SAA.

## Przydatne komendy

```bash
gcloud config configurations create lab
```
Osobny profil gcloud dla labu, odpowiednik `aws --profile`.

```bash
gcloud <usługa> --help
gcloud ... --log-http
```
`--log-http` pokazuje surowe wywołania API. Szybko łapiesz, jaki zasób Terraforma odpowiada danej komendzie.

```bash
gcloud asset search-all-resources --scope=projects/PROJECT
```
Listuje wszystko, co stoi w projekcie. Przed `destroy` od razu widać, co zostało.

## Materiały

- Google Cloud Skills Boost — darmowe laby w ramach kursów.
- Dokumentacja „Google Cloud for AWS professionals” — Google sam robi mapowanie usług.
