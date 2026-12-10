locals {
  vpn = {
    hub = {
      resource_group_name = azurerm_resource_group.rg-w1-hub.name
      location            = azurerm_resource_group.rg-w1-hub.location
      subnet_id           = module.hub.subnet_id["GatewaySubnet"]
      peer                = "onprem"
      remote_ranges       = var.onprem.addressSpace
    }
    onprem = {
      resource_group_name = azurerm_resource_group.rg-w1-onprem.name
      location            = azurerm_resource_group.rg-w1-onprem.location
      subnet_id           = module.onprem.subnet_id["GatewaySubnet"]
      peer                = "hub"
      remote_ranges       = concat(var.hub.addressSpace, flatten([for ads in var.spokes : ads.addressSpace]))

    }
  }
}


resource "azurerm_public_ip" "pip-vgw" {
  for_each            = local.vpn
  name                = "pip-vgw-${each.key}"
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
}

//Virtual Network Gateway/VPN gateway



resource "azurerm_virtual_network_gateway" "vgw" {
  for_each            = local.vpn
  name                = "vgw-${each.key}"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  type                = "Vpn"
  vpn_type            = "RouteBased"

  active_active = false
  bgp_enabled   = false
  sku           = "VpnGw1AZ"
  generation    = "Generation1"
  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.pip-vgw[each.key].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = each.value.subnet_id
  }
}

//LBG

resource "azurerm_local_network_gateway" "lng" {
  for_each            = local.vpn
  name                = "lng-${each.value.peer}"
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  gateway_address     = azurerm_public_ip.pip-vgw[each.value.peer].ip_address
  address_space       = each.value.remote_ranges
}

//connection 
resource "azurerm_virtual_network_gateway_connection" "connection" {
  for_each                   = local.vpn
  name                       = "conn-${each.key}-to-${each.value.peer}"
  location                   = each.value.location
  resource_group_name        = each.value.resource_group_name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.vgw[each.key].id
  local_network_gateway_id   = azurerm_local_network_gateway.lng[each.key].id
  shared_key                 = var.vpn_shared_key
}


//Route-tables

resource "azurerm_route_table" "rt" {
  for_each                      = var.spokes
  name                          = "rt-${each.key}"
  resource_group_name           = azurerm_resource_group.rg-w1-spokes.name
  location                      = azurerm_resource_group.rg-w1-spokes.location
  bgp_route_propagation_enabled = true
}

resource "azurerm_route" "to-other-spoke" {
  for_each            = var.spokes
  name                = "to-other-spoke"
  resource_group_name = azurerm_resource_group.rg-w1-spokes.name
  route_table_name    = azurerm_route_table.rt[each.key].name
  next_hop_type       = "VirtualNetworkGateway"
  address_prefix      = flatten([for k, v in var.spokes : v.addressSpace if k != each.key])[0]
}

resource "azurerm_subnet_route_table_association" "rt-spoke-snet" {
  for_each       = var.spokes
  subnet_id      = module.spokes[each.key].subnet_id["snet-app"]
  route_table_id = azurerm_route_table.rt[each.key].id
}