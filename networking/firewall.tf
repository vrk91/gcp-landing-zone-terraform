/**
 * Firewall Rules — Study Notes
 *
 * GCP firewall default: implied deny-all ingress, allow-all egress
 * Best practice: add explicit deny rule at high priority so it's visible,
 * then add specific allows at lower priority numbers (lower = higher priority).
 *
 * IAP (Identity-Aware Proxy) range 35.235.240.0/20 — allows SSH/RDP
 * through IAP tunnel without exposing 22/3389 to the internet.
 */

resource "google_compute_firewall" "deny_all_ingress" {
  project   = var.host_project_id
  name      = "deny-all-ingress"
  network   = google_compute_network.shared_vpc.id
  priority  = 65534
  direction = "INGRESS"
  deny { protocol = "all" }
  source_ranges = ["0.0.0.0/0"]
  description   = "Explicit deny-all — override with specific allow rules"
}

resource "google_compute_firewall" "allow_internal" {
  project   = var.host_project_id
  name      = "allow-internal-rfc1918"
  network   = google_compute_network.shared_vpc.id
  priority  = 1000
  direction = "INGRESS"
  allow { protocol = "tcp" }
  allow { protocol = "udp" }
  allow { protocol = "icmp" }
  # RFC1918 private ranges — internal traffic only
  source_ranges = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
}

resource "google_compute_firewall" "allow_iap" {
  project       = var.host_project_id
  name          = "allow-iap-ssh-rdp"
  network       = google_compute_network.shared_vpc.id
  priority      = 1000
  direction     = "INGRESS"
  allow { protocol = "tcp"; ports = ["22", "3389"] }
  source_ranges = ["35.235.240.0/20"]  # Google IAP range only
  description   = "SSH and RDP via Identity-Aware Proxy — no public exposure"
}
