# 🌐 GCP Infrastructure with Terraform (todoapp)

This directory contains the **Infrastructure as Code (IaC)** configuration based on **Terraform** for automatic deployment and provisioning of the application on Google Cloud Platform (GCP).

## 🏗️ Infrastructure Architecture

The infrastructure automatically deploys the following resources:
- **Cloud Run**: Two containerized services for the frontend (`frontend-app`) and backend (`backend-api`).
- **Cloud SQL (PostgreSQL)**: A managed database instance within a private VPC network.
- **VPC Network & Serverless VPC Access**: Provides secure private connectivity between the Cloud Run backend service and the Cloud SQL database (without exposing database traffic to the public internet).
- **Artifact Registry**: A Docker repository to store application images.
- **Cloud Build Trigger**: An automated trigger for compiling and continuously deploying (CI/CD) on every push to the `main` branch.

---

## 🛠️ Step-by-Step Initial Setup Guide

To successfully spin up this infrastructure, several manual preparatory steps must be completed in the Google Cloud Console.

### Step 1. Manually Creating the GCP Project

1. Go to the [GCP Console](https://console.cloud.google.com/).
2. Click the project dropdown in the top bar and select **New Project**.
3. Specify the project name (e.g., `test-122133`). Take note of the **Project ID**, as it is needed to configure the variables in Terraform.
4. **Important**: Make sure billing (Billing Account) is enabled for the created project, as provisioning managed Cloud SQL databases requires a billing-enabled account.

---

### Step 2. Creating a Service Account for Terraform

Terraform requires access permissions to create and modify resources in your project. It is highly recommended to create a dedicated Service Account and generate a JSON key for it.

1. In the GCP Console, navigate to **IAM & Admin** > **Service Accounts**.
2. Click **Create Service Account**:
   - **Service account name**: `terraform-deployer`
   - **Service account ID**: `terraform-deployer`
3. At the role assignment step (Grant this service account access to project), assign the following roles (for simplicity of the initial setup, you can assign the **Owner** role, or target specific ones):
   - `Owner` (Project Owner) — *recommended for a quick start, as Terraform needs to manage IAM roles for other services.*
4. After creation, find your service account in the list, and go to the **Keys** tab.
5. Click **Add Key** > **Create new key** in **JSON** format. The key will be downloaded automatically to your computer.
6. Save this file in a secure location (e.g., `~/.gcp/gcp-devops-111222.json`).
7. Open the [provider.tf](file:///Users/mt/Documents/code/k8s/gcp/provider.tf) file and uncomment the `credentials` line, specifying the correct path to your key file:
   ```hcl
   provider "google" {
     credentials = file("~/.gcp/gcp-devops-111222.json")
     project     = var.project_id
     region      = var.region
   }
   ```

---

### Step 3. Manually Connecting the GitHub Repository to Cloud Build (Ver 1)

**Warning!** Terraform can create the trigger (`google_cloudbuild_trigger`), but the GitHub repository itself must be connected to your GCP project first. This is done manually (via the first-generation integration, as it is simpler than the 2nd generation (**Ver 1 / Classic**)):

1. In the GCP Console, navigate to **Cloud Build** > **Triggers**.
2. In the top navigation bar, click **Manage Repositories**.
3. Click **Connect Repository**.
4. Choose the source: **GitHub (Cloud Build GitHub App)** — this is the **Ver 1 integration**.
   > *Do not use "GitHub Enterprise" or the 2nd-generation connection (Repositories 2nd Gen / Developer Connect), as the Terraform trigger configuration is set up for the 1st-generation integration (`github` block).*
5. Authorize your GitHub account, granting the **Google Cloud Build** app access to your repository (e.g., `k8s-test-app`).
6. Select the target repository from the list and click **Connect**.
7. Once connected successfully, **do not create a trigger manually** in the console UI — close the window. The trigger will be created automatically via Terraform!

---

### Step 4. Initialization and Deployment via Terraform

Once all manual steps are complete, you are ready to run Terraform.
For simplicity, you can use a temporary token if you are already authenticated via the command line:
   ```GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token) terraform apply```
or
   ```gcloud auth login```
Open your terminal in the infrastructure directory (means current directory where is this README.md file) and execute:

1. **Initialize Terraform** (download providers and modules):
   ```bash
   terraform init
   ```

2. **Verify Configuration** (review the list of resources to be created):
   ```bash
   terraform plan
   ```
   *Verify that the Project ID and repository name in `variables.tf` match your environment.*

3. **Apply Configuration**:
   ```bash
   terraform apply
   ```
   *Type `yes` to confirm the creation of the resources.*

---

## 🔄 CI/CD Automation

After a successful `terraform apply`:
1. A trigger named `todoapp-deploy-trigger` will be created.
2. Any subsequent `git push` to the `main` branch of your GitHub repository will automatically kick off the build pipeline:
   - Cloud Build will read build instructions from the `cloudbuild.yaml` file.
   - It will compile the backend and run tests.
   - It will build new Docker images for both the frontend and backend.
   - It will push these images to the Artifact Registry.
   - It will deploy/update the Cloud Run services (`backend-api` and `frontend-app`) with zero downtime (Zero-Downtime Rollout).

3. Don't forget to run `terraform destroy` when you are done working.