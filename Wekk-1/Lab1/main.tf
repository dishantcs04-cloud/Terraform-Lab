module "hub" {
  source              = "./modules/vnet"
  name                = "vnet-hub"
  location            = "canadacentral"
  resource_group_name = azurerm_resource_group.rg-w1-hub.name
  address_space       = var.hub.addressSpace
  subnets             = var.hub.subnets
}

module "spokes" {
  source              = "./modules/vnet"
  for_each            = var.spokes
  name                = "vnet-${each.key}"
  location            = azurerm_resource_group.rg-w1-spokes.location
  resource_group_name = azurerm_resource_group.rg-w1-spokes.name
  address_space       = each.value.addressSpace
  subnets             = each.value.subnets
}

module "onprem" {
  source              = "./modules/vnet"
  name                = "vnet-onprem"
  location            = "canadacentral"
  resource_group_name = azurerm_resource_group.rg-w1-onprem.name
  address_space       = var.onprem.addressSpace
  subnets             = var.onprem.subnets
}



