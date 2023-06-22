/**
 * Organization Policies — Study Notes
 *
 * Learning: Org policies enforce constraints at the org/folder/project level.
 * They're the security guardrails that prevent teams from making insecure choices.
 *
 * Key policies every GCP org should have:
 * - Require OS Login: enforces SSH key management via IAM instead of metadata
 * - Disable SA key creation: forces Workload Identity instead of key files
 * - Skip default network: prevents the insecure default VPC from being created
 * - Restrict external IPs: no public IPs on compute instances
 * - Uniform bucket access: disables per-object ACLs on GCS (use IAM only)
 */

locals {
  enforced_policies = {
    "constraints/compute.requireOsLogin"                         = true
    "constraints/iam.disableServiceAccountKeyCreation"           = true
    "constraints/compute.skipDefaultNetworkCreation"             = true
    "constraints/storage.uniformBucketLevelAccess"               = true
    "constraints/iam.automaticIamGrantsForDefaultServiceAccounts" = false
  }
}

resource "google_org_policy_policy" "boolean_constraints" {
  for_each = local.enforced_policies
  name     = "organizations/${var.org_id}/policies/${each.key}"
  parent   = "organizations/${var.org_id}"
  spec {
    rules { enforce = each.value ? "TRUE" : "FALSE" }
  }
}

# Deny all external (public) IPs on compute instances
resource "google_org_policy_policy" "no_external_ips" {
  name   = "organizations/${var.org_id}/policies/constraints/compute.vmExternalIpAccess"
  parent = "organizations/${var.org_id}"
  spec { rules { deny_all = "TRUE" } }
}

variable "org_id" { type = string; description = "GCP Organization ID" }
