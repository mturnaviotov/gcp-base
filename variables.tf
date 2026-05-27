variable "project_id" {
  default = "test-122133"
}

variable "region" {
  default = "europe-central2"
}

variable "db_name" {
  description = "The name of the database"
  type        = string
  default     = "myapp_db"
}

variable "github_owner" {
  description = "The owner of the GitHub repository"
  type        = string
  default     = "mturnaviotov"
}

variable "github_repo" {
  description = "The name of the GitHub repository"
  type        = string
  default     = "k8s-test-app"
}
