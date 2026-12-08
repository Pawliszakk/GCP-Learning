data "google_client_config" "current" {}

resource "google_service_account" "gke_nodes" {
  account_id   = "${local.env}-gke-nodes"
  display_name = "GKE nodes"
}

resource "google_project_iam_member" "gke_nodes" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/artifactregistry.reader",
  ])
  project = data.google_client_config.current.project
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_container_cluster" "this" {
  name                = "${local.env}-gke-euc2-01"
  location            = "europe-central2-a"
  deletion_protection = false

  network         = "gcp-learning-vpc"
  subnetwork      = "${local.env}-sn-net-gke-eucentral2"
  networking_mode = "VPC_NATIVE"

  ip_allocation_policy {
    cluster_secondary_range_name  = "${local.env}-gke-pods"
    services_secondary_range_name = "${local.env}-gke-services"
  }

  datapath_provider = "ADVANCED_DATAPATH"

  release_channel {
    channel = "REGULAR"
  }

  private_cluster_config {
    enable_private_nodes = true
  }

  control_plane_endpoints_config {
    dns_endpoint_config {
      allow_external_traffic = true
    }
    ip_endpoints_config {
      enabled = false
    }
  }

  workload_identity_config {
    workload_pool = "${data.google_client_config.current.project}.svc.id.goog"
  }
}

resource "google_container_node_pool" "spot" {
  name       = "spot-pool"
  cluster    = google_container_cluster.this.id
  location   = google_container_cluster.this.location
  node_count = 3

  node_config {
    machine_type    = "e2-standard-2"
    spot            = true
    disk_size_gb    = 30
    disk_type       = "pd-balanced"
    image_type      = "COS_CONTAINERD"
    service_account = google_service_account.gke_nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  depends_on = [google_project_iam_member.gke_nodes]
}