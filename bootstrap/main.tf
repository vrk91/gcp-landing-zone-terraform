/**
 * Bootstrap Module — Study Notes
 *
 * Learning: Before any Terraform can run, you need a "seed" project that holds
 * the Terraform service account and the GCS bucket for remote state.
 * This is the classic chicken-and-egg problem — bootstrapped manually once.
 *
 * Key concepts I learned:
 * - Why separate the bootstrap from other stages (limits blast radius)
 * - Why GCS versioning matters (state corruption recovery)
 * - Principle of least privilege on the Terraform SA
 */

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = { source = "hashicorp/google"; version = "~> 5.0" }
  }
  # NOTE: Bootstrap uses local state — all other stages use this GCS bucket
}

# Terraform service account — only gets what it needs, nothing more
resource "google_service_account" "terraform" {
  project      = var.seed_project_id
  account_id   = "terraform-automation"
  display_name = "Terraform Automation SA — managed by bootstrap"
}

# GCS bucket for Terraform state — versioning enabled for recovery
resource "google_storage_bucket" "tfstate" {
  project                     = var.seed_project_id
  name                        = "${var.seed_project_id}-tfstate"
  location                    = "US"
  uniform_bucket_level_access = true

  versioning { enabled = true }

  # Keep last 10 versions of state — enough history without runaway storage costs
  lifecycle_rule {
    condition { num_newer_versions = 10 }
    action    { type = "Delete" }
  }
}

# Output the backend config so other stages can reference it
output "state_bucket" { value = google_storage_bucket.tfstate.name }
output "terraform_sa"  { value = google_service_account.terraform.email }
