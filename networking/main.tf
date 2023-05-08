/**
 * Shared VPC Networking — Study Notes
 *
 * Learning: Why Shared VPC instead of standalone VPCs?
 * - Centralizes network admin (one team controls subnets/firewall)
 * - Service accounts in service projects can use shared subnets
 * - Reduces IP address sprawl across projects
 *
 * Key GCP resources:
 * - google_compute_network (the VPC itself)
 * - google_compute_subnetwork (subnets per region)
 * - google_compute_router + google_compute_router_nat (private egress)
 * - google_compute_shared_vpc_host_project (enables Shared VPC)
 */

resource "google_compute_network" "shared_vpc" {
  project                 = var.host_project_id
  name                    = "shared-vpc"
  auto_create_subnetworks = false  # Always false — we define subnets explicitly
  routing_mode            = "GLOBAL"
}

resource "google_compute_subnetwork" "subnets" {
  for_each = { for s in var.subnets : s.name => s }

  project                  = var.host_project_id
  name                     = each.value.name
  ip_cidr_range            = each.value.cidr
  region                   = each.value.region
  network                  = google_compute_network.shared_vpc.id
  private_ip_google_access = true  # Allows VMs without public IPs to reach Google APIs

  # Secondary ranges for GKE — pods and services need separate CIDR blocks
  dynamic "secondary_ip_range" {
    for_each = lookup(each.value, "secondary_ranges", [])
    content {
      range_name    = secondary_ip_range.value.name
      ip_cidr_range = secondary_ip_range.value.cidr
    }
  }

  # VPC flow logs — essential for network troubleshooting and security auditing
  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

# Cloud NAT — allows VMs with no public IP to reach the internet for updates
# One router per region (NAT is regional)
resource "google_compute_router" "nat_routers" {
  for_each = toset(distinct([for s in var.subnets : s.region]))
  project  = var.host_project_id
  name     = "nat-router-${each.value}"
  region   = each.value
  network  = google_compute_network.shared_vpc.id
}

resource "google_compute_router_nat" "nat" {
  for_each = google_compute_router.nat_routers
  project  = var.host_project_id
  name     = "cloud-nat-${each.key}"
  router   = each.value.name
  region   = each.value.region

  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  log_config { enable = true; filter = "ERRORS_ONLY" }
}
