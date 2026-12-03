resource "google_compute_instance" "rocky_euc2" {
  name         = "rocky-waw-01"
  machine_type = "e2-micro"
  zone         = "europe-central2-a"
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "rocky-linux-cloud/rocky-linux-10-optimized-gcp"
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.europe_central2.id
    network_ip = "10.10.0.10"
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
  }

  labels = {
    env = "lab"
    os  = "rocky10"
  }
}