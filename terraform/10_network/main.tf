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
# ---------- SUBNETS ----------

resource "google_compute_subnetwork" "this" {
  for_each      = local.subnets
  name          = "${local.env}-${each.key}"
  region        = each.value.region
  ip_cidr_range = each.value.cidr
  network       = google_compute_network.vpc_network.id
}

# ---------- GKE ----------
resource "google_compute_subnetwork" "gke-subnet" {
  name          = "${local.env}-sn-net-gke-eucentral2"
  region        = "europe-central2"
  ip_cidr_range = "10.0.0.0/24"
  network       = google_compute_network.vpc_network.id

  secondary_ip_range {
    range_name    = "${local.env}-gke-pods"
    ip_cidr_range = "10.100.0.0/16"
  }
  secondary_ip_range {
    range_name    = "${local.env}-gke-services"
    ip_cidr_range = "10.101.0.0/20"
  }
}
# ---------- GKE ----------

# ---------- ALB ----------

resource "google_compute_subnetwork" "proxy_only" {
  name          = "${local.env}-proxy-only-euc2"
  region        = "europe-central2"
  network       = google_compute_network.vpc_network.name
  ip_cidr_range = "10.40.0.0/23"
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}
# ---------- ALB ----------

# ---------- SUBNETS ----------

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

# ---------- DATABASES PEERING ----------
resource "google_compute_global_address" "psa_private_ip_range" {
  name          = "psa-private-ip-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  address       = "172.16.0.0"
  prefix_length = 16
  network       = google_compute_network.vpc_network.id
}

resource "google_service_networking_connection" "default" {
  network                 = google_compute_network.vpc_network.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_private_ip_range.name]
}

resource "google_compute_network_peering_routes_config" "peering_routes" {
  peering              = google_service_networking_connection.default.peering
  network              = google_compute_network.vpc_network.name
  import_custom_routes = true
  export_custom_routes = true
}
# ---------- DATABASES PEERING ----------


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
resource "google_compute_firewall" "inter_subnet_http" {
  name    = "subnets-to-subnets-http"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "icmp"
  }
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
  source_ranges      = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]
  destination_ranges = ["10.10.0.0/24", "10.20.0.0/24", "10.30.0.0/24"]
}
resource "google_compute_firewall" "opensearch_communication" {
  name    = "opensearch-dashboard-to-opensearch"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["9200"]
  }
  source_ranges = ["10.10.0.10/32"]
  destination_ranges = ["10.10.0.20/32", "10.10.0.30/32", "10.10.0.40/32"]
}

resource "google_compute_firewall" "opensearch_cluster" {
  name    = "opensearch-cluster-transport"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["9300"]
  }
  source_ranges      = ["10.10.0.20/32", "10.10.0.30/32", "10.10.0.40/32"]
  destination_ranges = ["10.10.0.20/32", "10.10.0.30/32", "10.10.0.40/32"]
}

resource "google_compute_firewall" "remote_subnets_to_opensearch" {
  name    = "bel-fra-subnets-to-opensearch"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["9200"]
  }
  source_ranges      = ["10.20.0.0/24", "10.30.0.0/24"]
  destination_ranges = ["10.10.0.20/32", "10.10.0.30/32", "10.10.0.40/32"]
}

resource "google_compute_firewall" "iap_to_dashboards" {
  name    = "iap-to-opensearch-dashboards"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["5601"]
  }
  source_ranges      = ["35.235.240.0/20"]
  destination_ranges = ["10.10.0.10/32"]
}

resource "google_compute_firewall" "gke_pods_to_opensearch" {
  name    = "gke-pods-to-opensearch"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["9200"]
  }
  source_ranges      = ["10.100.0.0/16"]
  destination_ranges = ["10.10.0.20/32"]
}
resource "google_compute_firewall" "alb_to_opensearch" {
  name    = "${local.env}-alb-to-opensearch"
  network = google_compute_network.vpc_network.name
  allow {
    protocol = "tcp"
    ports    = ["9200"]
  }
  source_ranges      = ["10.40.0.0/23", "35.191.0.0/16", "130.211.0.0/22"]
  destination_ranges = ["10.10.0.20/32", "10.10.0.30/32", "10.10.0.40/32"]
}
# ---------- FIREWALL ----------
