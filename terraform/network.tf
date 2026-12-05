resource "google_compute_network" "vpc_network" {
  name = "gcp-learning-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "europe_central2" {
  name          = "sn-waw"
  ip_cidr_range = "10.10.0.0/24"
  region        = "europe-central2"
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_subnetwork" "europe_west1" {
  name          = "sn-bel"
  ip_cidr_range = "10.20.0.0/24"
  region        = "europe-west1"
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_subnetwork" "europe_west3" {
  name          = "sn-fra"
  ip_cidr_range = "10.30.0.0/24"
  region        = "europe-west3"
  network       = google_compute_network.vpc_network.id
}

# Firewall
resource "google_compute_firewall" "default" {
  name    = "gcp-ssh-to-sn-waw"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  destination_ranges = ["10.10.0.0/24","10.20.0.0/24","10.30.0.0/24"]
}


resource "google_compute_router" "router_euc2" {
  name    = "router-euc2"
  network = google_compute_network.vpc_network.name
  region  = "europe-central2"
}

resource "google_compute_router_nat" "nat_euc2" {
  name                               = "nat-euc2"
  router                             = google_compute_router.router_euc2.name
  region                             = google_compute_router.router_euc2.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_router" "router_euw1" {
  name    = "router-euw1"
  network = google_compute_network.vpc_network.name
  region  = "europe-west1"
}

resource "google_compute_router_nat" "nat_euw1" {
  name                               = "nat-euw1"
  router                             = google_compute_router.router_euw1.name
  region                             = google_compute_router.router_euw1.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_router" "router_euw3" {
  name    = "router-euw3"
  network = google_compute_network.vpc_network.name
  region  = "europe-west3"
}

resource "google_compute_router_nat" "nat_euw3" {
  name                               = "nat-euw3"
  router                             = google_compute_router.router_euw3.name
  region                             = google_compute_router.router_euw3.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}