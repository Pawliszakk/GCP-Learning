# GCP-Learning

Learning project for GCP (coming from AWS). All infra in Terraform, deployed and torn down by hand.

### Infrastructure Diagram 
![Diagram](./docs/assets/png_gcp-learning.png)
```bash
# To update diagram in readme, run this command.

# macOS
/Applications/draw.io.app/Contents/MacOS/draw.io -x -f png -o ./docs/assets/png_gcp-learning.png gcp-learning.drawio

# Linux
xvfb-run -a drawio -x -f png -o ./docs/assets/png_gcp-learning.png gcp-learning.drawio --no-sandbox --disable-gpu
```

## TODO
- [] Create Jump Server with public access
- [] Create LB for opensearch


## Used Providers Documentation

### <img src="https://cdn.simpleicons.org/googlecloud" width="20"> hashicorp/google
https://registry.terraform.io/providers/hashicorp/google/latest/docs/

### <img src="https://cdn.simpleicons.org/hashicorp" width="20"> hashicorp/random
https://registry.terraform.io/providers/hashicorp/random/latest/docs/
