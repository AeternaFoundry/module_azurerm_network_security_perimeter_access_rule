variable "network_security_perimeter_access_rules" {
  description = <<EOT
Map of network_security_perimeter_access_rules, attributes below
Required:
    - direction
    - name
    - network_security_perimeter_profile_id
Optional:
    - address_prefixes
    - fqdns
    - service_tags
    - subscription_ids
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    direction                             = string
    name                                  = string
    network_security_perimeter_profile_id = string
    address_prefixes                      = optional(list(string))
    fqdns                                 = optional(list(string))
    service_tags                          = optional(list(string))
    subscription_ids                      = optional(list(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.network_security_perimeter_access_rules : (
        can(regex("(^[a-zA-Z0-9]+[a-zA-Z0-9_.-]{0,78}[a-zA-Z0-9_]+$)|(^[a-zA-Z0-9]$)", v.name))
      )
    ])
    error_message = "`name` must be between 1 and 80 characters long, start with a letter or number, end with a letter, number, or underscore, and may contain only letters, numbers, underscores (_), periods (.), or hyphens (-)."
  }
  validation {
    condition = alltrue([
      for k, v in var.network_security_perimeter_access_rules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.network_security_perimeter_profile_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.network_security_perimeter_access_rules : (
        contains(["Inbound", "Outbound"], v.direction)
      )
    ])
    error_message = "must be one of: \"Inbound\", \"Outbound\""
  }
  validation {
    condition = alltrue([
      for k, v in var.network_security_perimeter_access_rules : (
        v.subscription_ids == null || (alltrue([for x in v.subscription_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

