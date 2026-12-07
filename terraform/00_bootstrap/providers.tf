locals {
  env = "prod"
}
terraform {
  
  backend "gcs" {
    bucket = "gcp-learning-517007-prod-terraform-state-bucket"
    prefix = "00_bootstrap"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "6.8.0"
    }
  }
}

provider "google" {
  project = "gcp-learning-517007"
  region  = "europe-central2"
  zone    = "europe-central2-b"
}
