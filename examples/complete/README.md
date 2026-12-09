<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 5.0.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_container-registry"></a> [container-registry](#module\_container-registry) | ../../ | n/a |
| <a name="module_log-analytics"></a> [log-analytics](#module\_log-analytics) | terraform-az-modules/log-analytics/azurerm | 2.1.0 |
| <a name="module_private_dns_zone"></a> [private\_dns\_zone](#module\_private\_dns\_zone) | terraform-az-modules/private-dns/azurerm | 1.0.8 |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | terraform-az-modules/resource-group/azurerm | 1.0.4 |
| <a name="module_subnet"></a> [subnet](#module\_subnet) | terraform-az-modules/subnet/azurerm | 1.0.3 |
| <a name="module_vault"></a> [vault](#module\_vault) | terraform-az-modules/key-vault/azurerm | 3.2.0 |
| <a name="module_vnet"></a> [vnet](#module\_vnet) | terraform-az-modules/vnet/azurerm | 1.0.4 |

## Resources

| Name | Type |
|------|------|
| [azurerm_client_config.current_client_config](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_container_registry_admin_username"></a> [container\_registry\_admin\_username](#output\_container\_registry\_admin\_username) | The Username associated with the Container Registry Admin account |
| <a name="output_container_registry_id"></a> [container\_registry\_id](#output\_container\_registry\_id) | The ID of the Container Registry |
| <a name="output_container_registry_identity_principal_id"></a> [container\_registry\_identity\_principal\_id](#output\_container\_registry\_identity\_principal\_id) | The Principal ID for the Service Principal associated with the Managed Service Identity of the Container Registry |
| <a name="output_container_registry_identity_tenant_id"></a> [container\_registry\_identity\_tenant\_id](#output\_container\_registry\_identity\_tenant\_id) | The Tenant ID for the Service Principal associated with the Managed Service Identity of the Container Registry |
| <a name="output_container_registry_login_server"></a> [container\_registry\_login\_server](#output\_container\_registry\_login\_server) | The URL that can be used to log into the Container Registry |
| <a name="output_container_registry_private_endpoint"></a> [container\_registry\_private\_endpoint](#output\_container\_registry\_private\_endpoint) | The ID of the Azure Container Registry Private Endpoint |
| <a name="output_tags"></a> [tags](#output\_tags) | A mapping of tags which should be assigned to the Container Registry. |
<!-- END_TF_DOCS -->
