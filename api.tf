variable "gcp_service_list" {
  description = "The list of apis necessary for the project"
  type        = list(string)
  default = [
    "iam.googleapis.com",
    "compute.googleapis.com",         # Network
    "run.googleapis.com",             # Cloud Run
    "sqladmin.googleapis.com",        # Cloud SQL
    "artifactregistry.googleapis.com", # Docker registry
    "cloudbuild.googleapis.com",      # CI/CD
    "vpcaccess.googleapis.com",       # Cloud Run + SQL connection
    "servicenetworking.googleapis.com" # Private IP in SQL
  ]
}

resource "google_project_service" "resourcemanager" {
  project            = var.project_id
  service            = "cloudresourcemanager.googleapis.com"
  # disable_on_destroy = false
}

resource "google_project_service" "gcp_services" {
  for_each = toset(var.gcp_service_list)
  project  = var.project_id
  service  = each.key

  # disable_on_destroy = false
}