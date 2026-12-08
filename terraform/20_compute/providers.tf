locals {
  env = "prod"
}
terraform {

  backend "gcs" {
    bucket = "gcp-learning-517007-prod-terraform-state-bucket"
    prefix = "20_compute"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

provider "google" {
  project = "gcp-learning-517007"
  region  = "europe-central2"
  zone    = "europe-central2-b"
}
