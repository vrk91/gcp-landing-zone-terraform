variable "host_project_id" { type = string }
variable "subnets" {
  type = list(object({
    name   = string
    cidr   = string
    region = string
    secondary_ranges = optional(list(object({
      name = string
      cidr = string
    })), [])
  }))
}
