provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## ACR module call.
##-----------------------------------------------------------------------------
module "container-registry" {
  source              = "../../"
  name                = "core"
  environment         = "dev"
  label_order         = ["name", "environment", "location"]
  resource_group_name = "test"
  location            = "centralindia"
  encryption          = false
  enable_diagnostic   = false
}
