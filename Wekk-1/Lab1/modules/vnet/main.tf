terraform {
  required_version = ">= 1.15"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.0"
    }
  }

}


resource "azurerm_virtual_network" "VNet" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space

}

resource "azurerm_subnet" "subnet" {
  #checkov:skip=CKV2_AZURE_31:Lab only. NSG attached outside the module where needed (spoke1 snet-app); other test subnets don't need one

  for_each             = var.subnets
  name                 = each.key
  address_prefixes     = [each.value]
  virtual_network_name = azurerm_virtual_network.VNet.name
  resource_group_name  = var.resource_group_name
}