resource "google_compute_network" "vpc_network" {
  name                    = "gcp-learning-vpc"
  auto_create_subnetworks = false
}

locals {
  subnets = {
    sn-net-eucentral2 = { region = "europe-central2", cidr = "10.10.0.0/24" }
    sn-net-euwest1    = { region = "europe-west1", cidr = "10.20.0.0/24" }
    sn-net-euwest3    = { region = "europe-west3", cidr = "10.30.0.0/24" }
  }
  routers = {
    router-eucentral2 = { region = "europe-central2", nat = "nat-eucentral2" }
    router-euwest1    = { region = "europe-west1", nat = "nat-euwest1" }
    router-euwest3    = { region = "europe-west3", nat = "nat-euwest3" }
  }

}

resource "google_compute_subnetwork" "this" {
  for_each      = local.subnets
  name          = "${local.env}-${each.key}"
  region        = each.value.region
  ip_cidr_range = each.value.cidr
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_router" "this" {
  for_each = local.routers
  name     = "${local.env}-${each.key}"
  network  = google_compute_network.vpc_network.name
  region   = each.value.region
}

resource "google_compute_router_nat" "this" {
  for_each                           = local.routers
  name                               = "${local.env}-${each.value.nat}"
  router                             = google_compute_router.this[each.key].name
  region                             = each.value.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# ---------- FIREWALL ----------
resource "google_compute_firewall" "gcp_ssh" {
  name    = "gcp-ssh-to-sn-waw"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges      = ["35.235.240.0/20"]
  destination_ranges = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]
}

resource "google_compute_firewall" "inter_subnet_ping" {
  name    = "subnets-to-subnets-ping"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "icmp"
  }
  source_ranges      = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]
  destination_ranges = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]
}
# ---------- FIREWALL ----------
