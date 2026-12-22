locals {
  instances = {
<<<<<<< HEAD
    prod-rocky-euc2-01 = {
      disk_size = 20,
      region    = "europe-central2"
      zone      = "europe-central2-a",
      subnet    = "sn-net-eucentral2"
      image     = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip   = "10.10.0.10",
      startup   = "startup-rocky.sh"
      labels    = { env = "prod", os = "rocky10" }
    }
    prod-rocky-euc2-02 = {
      disk_size = 20,
      region    = "europe-central2"
      zone      = "europe-central2-b",
      subnet    = "sn-net-eucentral2"
      image     = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip   = "10.10.0.20",
      startup   = "startup-rocky.sh"
      labels    = { env = "prod", os = "rocky10" }
    }
    prod-ubuntu-euw1-01 = {
      disk_size = 10,
      region    = "europe-west1"
      zone      = "europe-west1-b",
      subnet    = "sn-net-euwest1"
      image     = "ubuntu-os-cloud/ubuntu-2604-lts-amd64",
      ipv4_ip   = "10.20.0.10",
      startup   = "startup-ubuntu.sh"
      labels    = { env = "prod", os = "ubuntu26" }
    }
    prod-ubuntu-euw1-02 = {
      disk_size = 10,
      region    = "europe-west1"
      zone      = "europe-west1-c",
      subnet    = "sn-net-euwest1"
      image     = "ubuntu-os-cloud/ubuntu-2604-lts-amd64",
      ipv4_ip   = "10.20.0.20",
      startup   = "startup-ubuntu.sh"
      labels    = { env = "prod", os = "ubuntu26" }
    }
    prod-rocky-euw3-01 = {
      disk_size = 20,
      region    = "europe-west3"
      zone      = "europe-west3-c",
      subnet    = "sn-net-euwest3"
      image     = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip   = "10.30.0.10",
      startup   = "startup-rocky.sh"
      labels    = { env = "prod", os = "rocky10" }
=======
    prod-rocky-waw-01 = {
      disk_size    = 20,
      region       = "europe-central2"
      zone         = "europe-central2-a",
      subnet       = "sn-net-eucentral2",
      machine_type = "e2-medium",
      image        = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip      = "10.10.0.10",
      startup      = "startup-rocky.sh"
      labels       = { env = "prod", os = "rocky10" }
    }
    prod-ubuntu-waw-02 = {
      disk_size    = 70,
      region       = "europe-central2"
      zone         = "europe-central2-b",
      subnet       = "sn-net-eucentral2",
      machine_type = "e2-standard-2",
      image        = "ubuntu-os-cloud/ubuntu-2604-lts-amd64",
      ipv4_ip      = "10.10.0.20",
      startup      = "startup-ubuntu.sh"
      labels       = { env = "prod", os = "ubuntu26" }
    }
    prod-ubuntu-bel-01 = {
      disk_size    = 10,
      region       = "europe-west1"
      zone         = "europe-west1-b",
      subnet       = "sn-net-euwest1",
      machine_type = "e2-micro",
      image        = "ubuntu-os-cloud/ubuntu-2604-lts-amd64",
      ipv4_ip      = "10.20.0.10",
      startup      = "startup-ubuntu.sh"
      labels       = { env = "prod", os = "ubuntu26" }
    }
    prod-rocky-fra-01 = {
      disk_size    = 20,
      region       = "europe-west3"
      zone         = "europe-west3-c",
      subnet       = "sn-net-euwest3",
      machine_type = "e2-micro",
      image        = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip      = "10.30.0.10",
      startup      = "startup-rocky.sh"
      labels       = { env = "prod", os = "rocky10" }
>>>>>>> ba477c8 (opensearch-start)
    }
    prod-rocky-euw3-02 = {
      disk_size = 20,
      region    = "europe-west3"
      zone      = "europe-west3-b",
      subnet    = "sn-net-euwest3"
      image     = "rocky-linux-cloud/rocky-linux-10-optimized-gcp",
      ipv4_ip   = "10.30.0.20",
      startup   = "startup-rocky.sh"
      labels    = { env = "prod", os = "rocky10" }
    }
  }
}

data "google_compute_subnetwork" "this" {
  for_each = local.instances
  name     = "${local.env}-${each.value.subnet}"
  region   = each.value.region
}

resource "google_compute_instance" "this" {
  for_each                  = local.instances
  name                      = each.key
  machine_type              = each.value.machine_type
  zone                      = each.value.zone
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = each.value.image
      size  = each.value.disk_size
      type  = "pd-balanced"
    }
  }
  network_interface {
    subnetwork = data.google_compute_subnetwork.this[each.key].id
    network_ip = each.value.ipv4_ip
  }

  scheduling {
    provisioning_model          = "SPOT"
    preemptible                 = true
    automatic_restart           = false
    on_host_maintenance         = "TERMINATE"
    instance_termination_action = "STOP"
  }

  metadata = {
    enable-oslogin = "TRUE"
    startup-script = file("${path.module}/scripts/${each.value.startup}")
  }

  labels = each.value.labels
}