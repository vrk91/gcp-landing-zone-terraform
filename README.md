# GCP Landing Zone — Self Learning Project

> ⚠️ **Learning Project** — Personal study code for understanding GCP enterprise
> landing zone patterns. Not production code. No company or proprietary data.

## What This Covers

| Module | Concepts Studied |
|--------|-----------------|
| `bootstrap/` | Terraform SA, remote GCS state, chicken-and-egg bootstrapping |
| `networking/` | Shared VPC, subnets, GKE secondary ranges, Cloud NAT, IAP firewall |
| `org-policies/` | Boolean constraints, OS Login, SA key restrictions, external IP policy |
| `logging/` | Org-level log sinks, BigQuery audit log dataset, writer identity IAM |

## Key Things I Learned

**Why Shared VPC?** Centralizes network control. Service projects can use
subnets without managing their own firewall rules.

**Why org policies instead of per-project config?** Org policies are enforced
even if someone manually changes project settings. They're the security net.

**Why separate logging project?** If a project is compromised, audit logs in
that same project could be deleted. Separate project = separate blast radius.

## Resources Used
- [Google Cloud Architecture Framework](https://cloud.google.com/architecture/framework)
- [Terraform Google Provider docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [GCP Landing Zone Blueprint](https://cloud.google.com/architecture/landing-zones)
