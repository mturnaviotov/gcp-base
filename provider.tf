terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.0"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

provider "google" {
  # credentials = file("~/.gcp/gcp-devops-111222.json")
  project = var.project_id
  region  = var.region
}
