```bash
gcloud compute ssh prod-ubuntu-waw-02 --zone=europe-central2-b --tunnel-through-iap
```

```bash
gcloud compute start-iap-tunnel prod-rocky-waw-01 5601 \
  --local-host-port=localhost:5601 --zone=europe-central2-a
```