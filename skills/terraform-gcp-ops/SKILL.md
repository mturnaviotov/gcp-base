---
name: gcp-terraform-ops
description: Operational workflows, safety standards, and troubleshooting guidelines for managing Terraform-based GCP resources in this repository.
---

# GCP Terraform Operations Skill

Use this skill when managing, modifying, or deploying infrastructure within this repository.

## Infrastructure Architecture Overview
This project provisions a highly secure, serverless application environment on Google Cloud Platform:
1. **VPC Network**: A main custom VPC network (`main-vpc`) with private IP address space allocated for internal resource communication via VPC Peering (`VPC_PEERING`).
2. **Database (Cloud SQL)**: A private PostgreSQL 15 instance (`main-db-instance`) with no public IP. It is accessible only from resources connected to the VPC network.
3. **Serverless Connectivity**: A Serverless VPC Access Connector (`vpc-conn`) routing outbound requests from Serverless services to the VPC.
4. **Backend (Cloud Run)**: A serverless API (`backend-api`) connected to the private database via the VPC Access Connector.
5. **Frontend (Cloud Run)**: A public-facing web interface (`frontend-app`) with open IAM invoker permissions (`allUsers`).
6. **Artifact Registry**: A Docker repository (`app-repo`) used to store Go/React container images.

## Core Operational Workflows

### 1. Authentication & Credentials Fallback
Do not hardcode static JSON credentials files in `provider.tf`. Instead, leverage local active credentials or Application Default Credentials (ADC):
- **Initialize ADC locally**:
  ```bash
  gcloud auth application-default login
  ```
- **Use active gcloud token**: If you run into authorization issues with Terraform CLI, export the active token before planning:
  ```bash
  export GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token)
  ```

### 2. Validation & Deployment Safety
Always perform dry-runs and checks before applying infrastructure changes:
1. **Format Check**: Ensure clean code formatting using `terraform fmt`.
2. **Syntax Validation**: Run `terraform validate` to verify configuration syntax.
3. **Dry Run (Plan)**: Run `terraform plan` to view planned modifications. Make sure stateful resources (like PostgreSQL) are not being marked for deletion/re-creation (`-/+`) unless explicitly desired.

### 3. Deletion Protection Settings
- **Development/Sandbox**: Keep `deletion_protection = false` configured for Cloud SQL and Cloud Run v2 services to allow rapid iterations, teardowns, and testing.
- **Production environments**: Always set `deletion_protection = true` for stateful databases and critical services before applying production manifests.

## Troubleshooting Guide

### Issue: "Project was deleted" or "No credentials loaded"
If Terraform plans fail with access errors:
1. Check the currently active gcloud project:
   ```bash
   gcloud config list --format="value(core.project)"
   ```
2. Set it to the active project (e.g., `test-122133`):
   ```bash
   gcloud config set project test-122133
   ```
3. Authenticate using ADC or refresh the active OAuth access token:
   ```bash
   gcloud auth application-default login
   ```

### Issue: VPC Peering or Access Connector conflicts
If Serverless VPC Access Connector setup fails:
- Confirm that the IP CIDR range `10.8.0.0/28` is not occupied by other resources or subnets in the VPC.
- Verify that both the `vpcaccess.googleapis.com` and `servicenetworking.googleapis.com` APIs are enabled.
