/**
 * Centralized Logging — Study Notes
 *
 * Learning: In a multi-project org, you want all audit logs flowing
 * to ONE place. GCP log sinks let you export logs from a folder or org
 * to BigQuery (for querying) and GCS (for long-term archival).
 *
 * Useful log types to capture:
 * - cloudaudit.googleapis.com/activity  → who did what (Admin Activity)
 * - cloudaudit.googleapis.com/data_access → data reads (verbose, filter carefully)
 * - compute.googleapis.com/vpc_flows → network traffic
 */

# Org-level sink — captures logs from ALL projects in the org
resource "google_logging_organization_sink" "audit_to_bigquery" {
  name             = "org-audit-logs-bq"
  org_id           = var.org_id
  destination      = "bigquery.googleapis.com/projects/${var.log_project_id}/datasets/${google_bigquery_dataset.audit_logs.dataset_id}"
  include_children = true  # capture from all child projects/folders

  filter = <<-EOT
    logName=~"cloudaudit.googleapis.com%2Factivity"
    OR logName=~"cloudaudit.googleapis.com%2Fsystem_event"
  EOT
}

resource "google_bigquery_dataset" "audit_logs" {
  project    = var.log_project_id
  dataset_id = "org_audit_logs"
  location   = "US"

  # Retain 2 years of audit logs (common compliance requirement)
  default_table_expiration_ms = 63072000000
}

# Grant the sink's writer SA permission to write to BigQuery
resource "google_bigquery_dataset_iam_member" "sink_writer" {
  project    = var.log_project_id
  dataset_id = google_bigquery_dataset.audit_logs.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_organization_sink.audit_to_bigquery.writer_identity
}

variable "org_id"        { type = string }
variable "log_project_id" { type = string }
