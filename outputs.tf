##-----------------------------------------------------------------------------
## Azure Container Registry
## one() and try() keep every output null with enabled = false.
##-----------------------------------------------------------------------------

output "container_registry_id" {
  value       = one(azurerm_container_registry.main[*].id)
  description = "The ID of the newly created Container Registry."
}

output "container_registry_login_server" {
  value       = one(azurerm_container_registry.main[*].login_server)
  description = "The login server URL of the newly created Container Registry."
}

output "container_registry_admin_username" {
  value       = var.admin_enabled ? one(azurerm_container_registry.main[*].admin_username) : null
  description = "The admin username of the newly created Container Registry, if admin access is enabled."
}

output "container_registry_admin_password" {
  value       = var.admin_enabled ? one(azurerm_container_registry.main[*].admin_password) : null
  sensitive   = true
  description = "The admin password of the newly created Container Registry, if admin access is enabled."
}

##-----------------------------------------------------------------------------
## Managed Identity
##-----------------------------------------------------------------------------

output "container_registry_identity_principal_id" {
  value       = try(one(azurerm_container_registry.main[*]).identity[0].principal_id, null)
  description = "The Principal ID of the Managed Service Identity assigned to the newly created Container Registry."
}

output "container_registry_identity_tenant_id" {
  value       = try(one(azurerm_container_registry.main[*]).identity[0].tenant_id, null)
  description = "The Tenant ID of the Managed Service Identity assigned to the newly created Container Registry."
}

##-----------------------------------------------------------------------------
## Scope Map & Token (Premium SKU)
##-----------------------------------------------------------------------------

output "container_registry_scope_map_id" {
  value       = var.scope_map != null ? [for k in azurerm_container_registry_scope_map.main : k.id] : null
  description = "List of IDs for the newly created Container Registry scope maps (Premium SKU only)."
}

output "container_registry_token_id" {
  value       = var.scope_map != null ? [for k in azurerm_container_registry_token.main : k.id] : null
  description = "List of IDs for the newly created Container Registry tokens (Premium SKU only)."
}

##-----------------------------------------------------------------------------
## Webhook
##-----------------------------------------------------------------------------

output "container_registry_webhook_id" {
  value       = var.container_registry_webhooks != null ? [for k in azurerm_container_registry_webhook.main : k.id] : null
  description = "List of IDs for the newly created Container Registry webhooks."
}

##-----------------------------------------------------------------------------
## Private Endpoint & DNS
##-----------------------------------------------------------------------------

output "container_registry_private_endpoint" {
  value       = one(azurerm_private_endpoint.main[*].id)
  description = "The ID of the newly created Azure Container Registry Private Endpoint, if enabled."
}

##-----------------------------------------------------------------------------
## Key Vault Integration
##-----------------------------------------------------------------------------

output "key_vault_key_id" {
  value       = one(azurerm_key_vault_key.main[*].id)
  description = "The ID of the newly created Key Vault Key used for ACR encryption."
}

output "user_assigned_identity_id" {
  value       = one(azurerm_user_assigned_identity.identity[*].id)
  description = "The ID of the newly created User Assigned Identity for ACR encryption."
}

output "user_assigned_identity_principal_id" {
  value       = one(azurerm_user_assigned_identity.identity[*].principal_id)
  description = "The Principal ID of the newly created User Assigned Identity for ACR encryption."
}

##-----------------------------------------------------------------------------
## Diagnostic Settings
##-----------------------------------------------------------------------------

output "diagnostic_setting_id" {
  value       = one(azurerm_monitor_diagnostic_setting.acr-diag[*].id)
  description = "The ID of the newly created Diagnostic Setting for the Container Registry."
}

##-----------------------------------------------------------------------------
## Tags
##-----------------------------------------------------------------------------
output "tags" {
  value       = try(module.labels.tags, null)
  description = "A mapping of tags which should be assigned to the Container Registry."

}
