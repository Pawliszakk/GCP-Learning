data "google_compute_network" "vpc" {
  name = "gcp-learning-vpc"
}

resource "random_id" "db" {
  byte_length = 4
}

resource "google_sql_database_instance" "postgres_master" {
  name             = "${local.env}-postgres-master-euc2-${random_id.db.hex}"
  region           = "europe-central2"
  database_version = "POSTGRES_18"

  settings {
    edition   = "ENTERPRISE"
    disk_size = 10
    tier      = "db-g1-small"
    ip_configuration {
      ipv4_enabled    = "false"
      private_network = data.google_compute_network.vpc.id
    }
  }
  deletion_protection = false
}

resource "google_sql_database_instance" "postgres_01_replica_01" {
  name                 = "${local.env}-postgres-replica-euw1-${random_id.db.hex}"
  master_instance_name = google_sql_database_instance.postgres_master.name
  region               = "europe-west1"
  database_version     = google_sql_database_instance.postgres_master.database_version

  settings {
    edition   = "ENTERPRISE"
    tier      = "db-g1-small"
    disk_size = 10
    ip_configuration {
      ipv4_enabled    = false
      private_network = data.google_compute_network.vpc.id
    }
  }
  deletion_protection = false
}
