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