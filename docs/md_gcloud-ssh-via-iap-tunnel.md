# SSH przez IAP

## Spis maszyn

| Maszyna | IP | Strefa | Rola |
|---|---|---|---|
| prod-rocky-waw-01 | 10.10.0.10 | europe-central2-a | OpenSearch Dashboards |
| prod-ubuntu-waw-02 | 10.10.0.20 | europe-central2-b | OpenSearch |
| prod-ubuntu-waw-03 | 10.10.0.30 | europe-central2-a | OpenSearch |
| prod-ubuntu-waw-04 | 10.10.0.40 | europe-central2-c | OpenSearch |
| prod-ubuntu-bel-01 | 10.20.0.10 | europe-west1-b | Ubuntu |
| prod-rocky-fra-01 | 10.30.0.10 | europe-west3-c | Rocky |

## SSH

```bash
gcloud compute ssh prod-rocky-waw-01 --zone=europe-central2-a --tunnel-through-iap
```

```bash
gcloud compute ssh prod-ubuntu-waw-02 --zone=europe-central2-b --tunnel-through-iap
```

```bash
gcloud compute ssh prod-ubuntu-waw-03 --zone=europe-central2-a --tunnel-through-iap
```

```bash
gcloud compute ssh prod-ubuntu-waw-04 --zone=europe-central2-c --tunnel-through-iap
```

```bash
gcloud compute ssh prod-ubuntu-bel-01 --zone=europe-west1-b --tunnel-through-iap
```

```bash
gcloud compute ssh prod-rocky-fra-01 --zone=europe-west3-c --tunnel-through-iap
```

## Dashboards (http://localhost:5601)

```bash
gcloud compute start-iap-tunnel prod-rocky-waw-01 5601 \
  --local-host-port=localhost:5601 --zone=europe-central2-a
```
