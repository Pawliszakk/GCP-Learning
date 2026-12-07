locals {
  env = "prod"
}
# https://registry.terraform.io/providers/hashicorp/google/latest/docs/
terraform {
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
