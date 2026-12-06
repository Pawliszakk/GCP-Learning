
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

resource "google_sql_database_instance" "postgres_01_master" {
  name             = "${local.env}-euc2-postgres-master-replica-01"
  region           = "europe-central2"
  database_version = "POSTGRES_18"
  depends_on       = [google_service_networking_connection.default]

  settings {
    disk_size = 10
    tier      = "db-g1-small"
    ip_configuration {
      ipv4_enabled    = "false"
      private_network = google_compute_network.vpc_network.id
    }
  }
  deletion_protection = false
}

resource "google_compute_network_peering_routes_config" "peering_routes" {
  peering              = google_service_networking_connection.default.peering
  network              = google_compute_network.vpc_network.name
  import_custom_routes = true
  export_custom_routes = true
}


resource "google_sql_database_instance" "postgres_01_replica_01" {
  name                 = "${local.env}-euw1-postgres-replica-01"
  master_instance_name = google_sql_database_instance.postgres_01_master.name
  region               = "europe-west1"
  database_version     = google_sql_database_instance.postgres_01_master.database_version

  settings {
    edition   = "ENTERPRISE"
    tier      = "db-g1-small"
    disk_size = 10
    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.vpc_network.id
    }
  }
  deletion_protection = false
}
