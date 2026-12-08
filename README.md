# GCP-Learning

Learning project for GCP (coming from AWS). All infra in Terraform, deployed and torn down by hand.

### Infrastructure Diagram 
![Diagram](./docs/assets/gcp-learning.png)
```bash
# To update diagram in readme, run this command.
xvfb-run -a drawio -x -f png -o ./docs/assets/gcp-learning.png gcp-learning.drawio --no-sandbox --disable-gpu
```

## TODO
- [] Create Jump Server with public access
- [] Update diagram, GKE subnet and placement

## Used Providers Documentation

### <img src="https://cdn.simpleicons.org/googlecloud" width="20"> hashicorp/google
https://registry.terraform.io/providers/hashicorp/google/latest/docs/

### <img src="https://cdn.simpleicons.org/hashicorp" width="20"> hashicorp/random
https://registry.terraform.io/providers/hashicorp/random/latest/docs/
