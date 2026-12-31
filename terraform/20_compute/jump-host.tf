# variable "my_ip_cidr" {
#   description = "Public IP allowed to SSH to the jump host, e.g. 1.2.3.4/32"
#   type        = string
# }
# resource "google_compute_instance" "jump" {
#   name                      = "${local.env}-jump-waw-01"
#   machine_type              = "e2-micro"
#   zone                      = "europe-central2-a"
#   tags                      = ["jump"]
#   allow_stopping_for_update = true

#   boot_disk {
#     initialize_params {
#       image = "ubuntu-os-cloud/ubuntu-2604-lts-amd64"
#       size  = 10
#       type  = "pd-balanced"
#     }
#   }

#   network_interface {
#     subnetwork = "${local.env}-sn-net-eucentral2"
#     network_ip = "10.10.0.170"
#     access_config {} # public IP
#   }

#   metadata = {
#     enable-oslogin = "TRUE"
#     startup-script = file("${path.module}/scripts/startup-jump-host.sh")
#   }

#   labels = { env = local.env, os = "ubuntu26" }
# }

# resource "google_compute_firewall" "ssh_to_jump" {
#   name          = "ssh-to-jump"
#   network       = "gcp-learning-vpc"
#   source_ranges = [var.my_ip_cidr]
#   target_tags   = ["jump"]

#   allow {
#     protocol = "tcp"
#     ports    = ["2004"]
#   }
# }

# resource "google_compute_firewall" "jump_to_vms" {
#   name        = "jump-to-vms"
#   network     = "gcp-learning-vpc"
#   source_tags = ["jump"]
#   destination_ranges = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]

#   allow {
#     protocol = "tcp"
#     ports    = ["22"]
#   }
# }

# output "jump_public_ip" {
#   value = google_compute_instance.jump.network_interface[0].access_config[0].nat_ip
# }
