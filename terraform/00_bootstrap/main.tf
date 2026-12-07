data "google_client_config" "current" {}

resource "google_storage_bucket" "terraform_state_bucket" {
  name          = "${data.google_client_config.current.project}-${local.env}-terraform-state-bucket"
  location      = "EUROPE-CENTRAL2"
  storage_class = "STANDARD"
  uniform_bucket_level_access = true
}