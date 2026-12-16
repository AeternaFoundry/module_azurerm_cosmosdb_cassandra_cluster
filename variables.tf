variable "cosmosdb_cassandra_clusters" {
  description = <<EOT
Map of cosmosdb_cassandra_clusters, attributes below
Required:
    - default_admin_password (or both of the two fields below)
    - default_admin_password_key_vault_id (with default_admin_password_key_vault_secret_name, reads default_admin_password from Key Vault instead)
    - default_admin_password_key_vault_secret_name (with default_admin_password_key_vault_id, reads default_admin_password from Key Vault instead)
    - delegated_management_subnet_id
    - location
    - name
    - resource_group_name
Optional:
    - authentication_method
    - client_certificate_pems
    - external_gossip_certificate_pems
    - external_seed_node_ip_addresses
    - hours_between_backups
    - repair_enabled
    - tags
    - version
    - identity (block):
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    default_admin_password                       = optional(string)
    default_admin_password_key_vault_id          = optional(string)
    default_admin_password_key_vault_secret_name = optional(string)
    delegated_management_subnet_id               = string
    location                                     = string
    name                                         = string
    resource_group_name                          = string
    authentication_method                        = optional(string)
    client_certificate_pems                      = optional(list(string))
    external_gossip_certificate_pems             = optional(list(string))
    external_seed_node_ip_addresses              = optional(list(string))
    hours_between_backups                        = optional(number)
    repair_enabled                               = optional(bool)
    tags                                         = optional(map(string))
    version                                      = optional(string)
    identity = optional(object({
      type = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.default_admin_password != null || (v.default_admin_password_key_vault_id != null && v.default_admin_password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set default_admin_password, or both default_admin_password_key_vault_id and default_admin_password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        (v.default_admin_password_key_vault_id == null) == (v.default_admin_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both default_admin_password_key_vault_id and default_admin_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        can(regex("^(/[^/]+/[^/]+)+$", v.delegated_management_subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.default_admin_password == null || (length(v.default_admin_password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.authentication_method == null || (contains(["None", "Cassandra"], v.authentication_method))
      )
    ])
    error_message = "must be one of: \"None\", \"Cassandra\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.identity == null || (contains(["SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.version == null || (contains(["3.11", "4.0", "4.1", "5.0"], v.version))
      )
    ])
    error_message = "must be one of: \"3.11\", \"4.0\", \"4.1\", \"5.0\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_cassandra_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

