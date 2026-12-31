locals {
  opensearch_nodes = toset(["prod-ubuntu-waw-02", "prod-ubuntu-waw-03", "prod-ubuntu-waw-04"])
  region           = "europe-central2"
  network          = "gcp-learning-vpc"
  subnet           = "${local.env}-sn-net-eucentral2"
}

resource "google_compute_instance_group" "os" {
  for_each  = local.opensearch_nodes
  name      = "${each.key}-ig"
  zone      = google_compute_instance.this[each.key].zone
  instances = [google_compute_instance.this[each.key].self_link]
  named_port {
    name = "opensearch"
    port = 9200
  }
}

resource "google_compute_region_health_check" "os" {
  name   = "${local.env}-os-hc"
  region = local.region
  tcp_health_check {
    port = 9200
  }
}

resource "google_compute_region_backend_service" "os" {
  name                  = "${local.env}-os-backend"
  region                = local.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  protocol              = "HTTPS"
  port_name             = "opensearch"
  health_checks         = [google_compute_region_health_check.os.id]

  dynamic "backend" {
    for_each = google_compute_instance_group.os
    content {
      group           = backend.value.id
      balancing_mode  = "UTILIZATION"
      capacity_scaler = 1.0
    }
  }
}

resource "google_compute_region_url_map" "os" {
  name            = "${local.env}-os-alb"
  region          = local.region
  default_service = google_compute_region_backend_service.os.id
}

resource "google_compute_region_ssl_certificate" "os" {
  name_prefix = "${local.env}-os-"
  region      = local.region
  certificate = file("${path.module}/certs/os.crt")
  private_key = file("${path.module}/certs/os.key")
  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_target_https_proxy" "os" {
  name             = "${local.env}-os-https"
  region           = local.region
  url_map          = google_compute_region_url_map.os.id
  ssl_certificates = [google_compute_region_ssl_certificate.os.id]
}

resource "google_compute_address" "os" {
  name         = "${local.env}-os-alb-ip"
  region       = local.region
  subnetwork   = local.subnet
  address_type = "INTERNAL"
  address      = "10.10.0.100"
}

resource "google_compute_forwarding_rule" "os" {
  name                  = "${local.env}-os-fr"
  region                = local.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  network               = local.network
  subnetwork            = local.subnet
  ip_address            = google_compute_address.os.id
  port_range            = "9200"
  target                = google_compute_region_target_https_proxy.os.id
  allow_global_access   = true
}
