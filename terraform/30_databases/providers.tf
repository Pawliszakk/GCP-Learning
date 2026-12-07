locals {
  env = "prod"
}
terraform {

  backend "gcs" {
    bucket = "gcp-learning-517007-prod-terraform-state-bucket"
    prefix = "30_databases"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "6.8.0"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

provider "google" {
  project = "gcp-learning-517007"
  region  = "europe-central2"
  zone    = "europe-central2-b"
}
