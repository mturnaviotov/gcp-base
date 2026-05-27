data "google_project" "project" {}

resource "google_artifact_registry_repository" "my_repo" {
  location      = var.region
  repository_id = "app-repo"
  description   = "Docker repository for Go and React app"
  format        = "DOCKER"
  depends_on    = [google_project_service.gcp_services]
}

resource "google_cloud_run_v2_service" "backend" {
  name                = "backend-api"
  location            = var.region
  deletion_protection = false
  depends_on          = [google_project_service.gcp_services]

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
    ]
  }

  template {
    vpc_access {
      connector = google_vpc_access_connector.connector.id
      egress    = "ALL_TRAFFIC"
    }
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
      ports {
        container_port = 8080
      }

      env {
        name  = "DB_HOST"
        value = google_sql_database_instance.postgres.private_ip_address
      }
      env {
        name  = "DB_USER"
        value = google_sql_user.users.name
      }
      env {
        name  = "DB_PASSWORD"
        value = google_sql_user.users.password
      }
      env {
        name  = "DB_NAME"
        value = google_sql_database.database.name
      }
    }
  }
}

resource "google_cloud_run_v2_service" "frontend" {
  name                = "frontend-app"
  location            = var.region
  deletion_protection = false
  depends_on          = [google_project_service.gcp_services]

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
    ]
  }

  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
      ports {
        container_port = 80
      }
    }
  }
}

resource "google_cloudbuild_trigger" "todoapp_trigger" {
  name            = "todoapp-deploy-trigger"
  location        = "global"
  description     = "Trigger to deploy todoapp on push to main branch"
  project         = var.project_id
  service_account = "projects/${var.project_id}/serviceAccounts/${data.google_project.project.number}-compute@developer.gserviceaccount.com"

  ignored_files = [
    "README*.*",
    "gcp/**"
  ]

  github {
    owner = var.github_owner
    name  = var.github_repo
    push {
      branch = "^main$"
    }
  }

  filename   = "cloudbuild.yaml"
  depends_on = [google_project_service.gcp_services]
}
