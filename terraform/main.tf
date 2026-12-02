terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
      version = "6.8.0"
    }
  }
}

provider "google" {
  project = "gcp-learning-manual"
  region  = "europe-central2"
  zone    = "europe-central2-b"
}


