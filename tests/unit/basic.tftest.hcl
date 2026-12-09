mock_provider "azurerm" {
  mock_resource "azurerm_container_registry" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ContainerRegistry/registries/coredevcentralindiaacr"
    }
  }
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id        = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mid-acr-test"
      client_id = "00000000-0000-0000-0000-000000000001"
    }
  }
  mock_resource "azurerm_key_vault_key" {
    defaults = {
      id = "https://kv-test.vault.azure.net/keys/cmk-key-acr-test/00000000000000000000000000000000"
    }
  }
}

variables {
  name                = "core"
  environment         = "test"
  location            = "centralindia"
  resource_group_name = "rg-test"
}

# Every optional input left at its default except the key vault and the
# workspace that default encryption and diagnostics need.
run "defaults" {
  command = plan

  variables {
    key_vault_id               = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.KeyVault/vaults/kv-test"
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/log-test"
  }

  assert {
    condition     = azurerm_container_registry.main[0].sku == "Premium"
    error_message = "Default SKU should be Premium."
  }

  assert {
    condition     = azurerm_container_registry.main[0].public_network_access_enabled == false
    error_message = "Public network access should be off by default."
  }

  assert {
    condition     = azurerm_container_registry.main[0].admin_enabled == false
    error_message = "Admin user should be off by default."
  }

  assert {
    condition     = length(azurerm_key_vault_key.main) == 1 && length(azurerm_role_assignment.identity_assigned) == 1
    error_message = "Default encryption should create the CMK key and its role assignment."
  }

  assert {
    condition     = length(azurerm_container_registry.main[0].encryption) == 1
    error_message = "Default encryption should set the encryption block."
  }
}

# Same inputs as examples/basic.
run "basic" {
  command = plan

  variables {
    encryption        = false
    enable_diagnostic = false
  }

  assert {
    condition     = length(azurerm_key_vault_key.main) == 0 && length(coalesce(azurerm_container_registry.main[0].encryption, [])) == 0
    error_message = "No CMK key or encryption block when encryption is off."
  }

  assert {
    condition     = length(azurerm_user_assigned_identity.identity) == 0 && length(azurerm_role_assignment.identity_assigned) == 0
    error_message = "No CMK identity or role assignment when encryption is off."
  }

  assert {
    condition     = azurerm_container_registry.main[0].identity[0].type == "SystemAssigned"
    error_message = "Only the system assigned identity when encryption is off."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.acr-diag) == 0 && length(azurerm_private_endpoint.main) == 0
    error_message = "No diagnostic setting or private endpoint when they are off."
  }
}

# georeplications with global_endpoint_routing_enabled (azurerm >= 5.0.0).
run "georeplications" {
  command = plan

  variables {
    encryption        = false
    enable_diagnostic = false
    georeplications = [
      {
        location                        = "southindia"
        zone_redundancy_enabled         = false
        global_endpoint_routing_enabled = true
      }
    ]
  }

  assert {
    condition     = length(azurerm_container_registry.main[0].georeplications) == 1
    error_message = "One georeplication expected."
  }

  assert {
    condition     = one(azurerm_container_registry.main[0].georeplications).global_endpoint_routing_enabled == true
    error_message = "global_endpoint_routing_enabled should be passed through."
  }
}

# Private endpoint and diagnostic setting.
run "private_endpoint_and_diagnostics" {
  command = plan

  variables {
    encryption                 = false
    enable_private_endpoint    = true
    subnet_id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test/subnets/snet-test"
    private_dns_zone_ids       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io"
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/log-test"
    logs = [
      { category = "ContainerRegistryLoginEvents" }
    ]
  }

  assert {
    condition     = length(azurerm_private_endpoint.main) == 1
    error_message = "Private endpoint expected."
  }

  assert {
    condition     = one(azurerm_private_endpoint.main[0].private_service_connection).subresource_names == tolist(["registry"])
    error_message = "Private endpoint should target the registry subresource."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.acr-diag) == 1
    error_message = "Diagnostic setting expected."
  }
}

# Default encryption without a key vault is rejected at plan.
run "encryption_needs_key_vault" {
  command = plan

  variables {
    enable_diagnostic = false
  }

  expect_failures = [var.encryption]
}

# Default diagnostics without a destination is rejected at plan.
run "diagnostics_need_destination" {
  command = plan

  variables {
    encryption = false
  }

  expect_failures = [var.enable_diagnostic]
}

# encryption = true on a non-Premium SKU: no key, since only Premium
# registries take a customer managed key (the encryption block is Premium only).
run "encryption_standard_creates_no_key" {
  command = plan

  variables {
    enable_diagnostic = false
    key_vault_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.KeyVault/vaults/kv-test"
    container_registry_config = {
      sku                       = "Standard"
      quarantine_policy_enabled = false
      zone_redundancy_enabled   = false
    }
  }

  assert {
    condition     = length(azurerm_key_vault_key.main) == 0 && length(coalesce(azurerm_container_registry.main[0].encryption, [])) == 0
    error_message = "A Standard registry gets no CMK key and no encryption block."
  }

  assert {
    condition     = length(azurerm_user_assigned_identity.identity) == 1 && output.key_vault_key_id == null
    error_message = "The identity stays as before; key_vault_key_id is null."
  }
}

# Non-Premium without encryption plans.
run "standard_without_encryption" {
  command = plan

  variables {
    encryption        = false
    enable_diagnostic = false
    container_registry_config = {
      sku                       = "Standard"
      quarantine_policy_enabled = false
      zone_redundancy_enabled   = false
    }
  }

  assert {
    condition     = azurerm_container_registry.main[0].sku == "Standard" && length(azurerm_key_vault_key.main) == 0
    error_message = "A Standard registry without encryption gets no CMK key."
  }
}

# enabled = false: nothing is created and every output is null.
run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(azurerm_container_registry.main) == 0 && length(azurerm_key_vault_key.main) == 0 && length(azurerm_user_assigned_identity.identity) == 0 && length(azurerm_role_assignment.identity_assigned) == 0
    error_message = "enabled = false should create nothing."
  }

  assert {
    condition = alltrue([
      output.container_registry_id == null,
      output.container_registry_login_server == null,
      output.container_registry_identity_principal_id == null,
      output.container_registry_identity_tenant_id == null,
      output.container_registry_private_endpoint == null,
      output.key_vault_key_id == null,
      output.user_assigned_identity_id == null,
      output.user_assigned_identity_principal_id == null,
      output.diagnostic_setting_id == null,
    ])
    error_message = "Every output should be null with enabled = false."
  }
}
