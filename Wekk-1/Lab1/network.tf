//Hub
resource "azurerm_resource_group" "rg-w1-hub" {
  name     = "rg-w1-hub"
  location = "canadacentral"
}
//Hub-Vnet
# resource "azurerm_virtual_network" "vnet-hub" {
#   name                = "vnet-hub"
#   location            = azurerm_resource_group.rg-w1-hub.location
#   resource_group_name = azurerm_resource_group.rg-w1-hub.name
#   address_space       = ["10.0.0.0/16"]
# }

moved {
  from = azurerm_virtual_network.vnet-hub
  to   = module.hub.azurerm_virtual_network.VNet
}


//Hub subnet
# resource "azurerm_subnet" "hub-snet-shared" {
#   name                 = "snet-shared"
#   resource_group_name  = azurerm_resource_group.rg-w1-hub.name
#   virtual_network_name = azurerm_virtual_network.vnet-hub.name
#   address_prefixes     = ["10.0.1.0/24"]
# }
moved {
  from = azurerm_subnet.hub-snet-shared
  to   = module.hub.azurerm_subnet.subnet["snet-shared"]
}

resource "azurerm_resource_group" "rg-w1-spokes" {
  name     = "rg-w1-spokes"
  location = "canadacentral"
}

# locals {
#   spoke_subnets = flatten([

#     for spoke_key, spoke in var.spokes : [
#       for subnet_name, cidr in spoke.subnets : {
#         spoke_key   = spoke_key
#         subnet_name = subnet_name
#         cidr        = cidr
#       }
#     ]
#   ])


#   map_spoke_subnets = {
#     for subnet in local.spoke_subnets : "${subnet.spoke_key}-${subnet.subnet_name}" => subnet
#   }
# }


# //spoke1-vnet
# resource "azurerm_virtual_network" "vnet-spokes" {

#   for_each            = var.spokes
#   resource_group_name = azurerm_resource_group.rg-w1-spokes.name
#   name                = "vnet-${each.key}"
#   address_space       = each.value.addressSpace
#   location            = azurerm_resource_group.rg-w1-spokes.location
# }

moved {
  from = azurerm_virtual_network.vnet-spokes["spoke1"]
  to   = module.spokes["spoke1"].azurerm_virtual_network.VNet
}

moved {
  from = azurerm_virtual_network.vnet-spokes["spoke2"]
  to   = module.spokes["spoke2"].azurerm_virtual_network.VNet
}

# //spoke subnets
# resource "azurerm_subnet" "spoke-subnets" {
#   for_each = local.map_spoke_subnets

#   name                 = each.value.subnet_name
#   resource_group_name  = azurerm_resource_group.rg-w1-spokes.name
#   virtual_network_name = azurerm_virtual_network.vnet-spokes[each.value.spoke_key].name
#   address_prefixes     = [each.value.cidr]
# }

moved {
  from = azurerm_subnet.spoke-subnets["spoke1-snet-app"]
  to   = module.spokes["spoke1"].azurerm_subnet.subnet[""]
}

moved {
  from = azursnet-apperm_subnet.spoke-subnets["spoke1-snet-pe"]
  to   = module.spokes["spoke1"].azurerm_subnet.subnet["snet-pe"]
}

moved {
  from = azurerm_subnet.spoke-subnets["spoke2-snet-app"]
  to   = module.spokes["spoke2"].azurerm_subnet.subnet["snet-app"]
}


//Peering

resource "azurerm_virtual_network_peering" "hub-to-spoke" {
  for_each                  = var.spokes
  name                      = "peer-hub-to-${each.key}"
  resource_group_name       = azurerm_resource_group.rg-w1-hub.name
  virtual_network_name      = module.hub.vnet_name
  remote_virtual_network_id = module.spokes[each.key].vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
}

resource "azurerm_virtual_network_peering" "spoke-to-hub" {
  for_each                  = var.spokes
  name                      = "peer-${each.key}-to-hub"
  resource_group_name       = azurerm_resource_group.rg-w1-spokes.name
  virtual_network_name      = module.spokes[each.key].vnet_name
  remote_virtual_network_id = module.hub.vnet_id
  allow_forwarded_traffic   = true
  use_remote_gateways       = true
  depends_on                = [azurerm_virtual_network_gateway.vgw]
}


//NSG

resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-spoke1-app"
  location            = azurerm_resource_group.rg-w1-spokes.location
  resource_group_name = azurerm_resource_group.rg-w1-spokes.name
}

// One resource, one rule per entry in var.security_rules (terraform.tfvars).
resource "azurerm_network_security_rule" "NSG-Rules" {
  for_each = var.security_rules

  # differs per rule -> comes from tfvars
  name                   = each.key
  priority               = each.value.priority
  direction              = each.value.direction
  access                 = each.value.access
  protocol               = each.value.protocol
  destination_port_range = each.value.destination_port_range
  source_address_prefix  = each.value.source_address_prefix

  # same for every rule -> written once here
  source_port_range           = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg-w1-spokes.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

// Rules were deployed as 3 separate resources. Point the old addresses at the
// new ones so Terraform keeps them instead of destroying and recreating.
moved {
  from = azurerm_network_security_rule.Allow-ICMP
  to   = azurerm_network_security_rule.NSG-Rules["AllowICMP"]
}

moved {
  from = azurerm_network_security_rule.Allow-TCP-80
  to   = azurerm_network_security_rule.NSG-Rules["AllowTCP80"]
}

moved {
  from = azurerm_network_security_rule.DenyAll
  to   = azurerm_network_security_rule.NSG-Rules["DenyAll"]
}


resource "azurerm_subnet_network_security_group_association" "nsg-spoke1-snet-app" {
  subnet_id                 = module.spokes["spoke1"].subnet_id["snet-app"]
  network_security_group_id = azurerm_network_security_group.nsg.id
}

//Private DNS Zone 

resource "azurerm_storage_account" "private-storage" {
  name                     = "stdishantprajapatiregio"
  resource_group_name      = azurerm_resource_group.rg-w1-spokes.name
  location                 = azurerm_resource_group.rg-w1-spokes.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  #checkov:skip=CKV_AZURE_59:Public access is disabled using the azurerm 5.x attribute name
  #checkov:skip=CKV_AZURE_33:Lab only, queue service not used, logging not needed
  #checkov:skip=CKV_AZURE_206:Lab only, LRS is enough, no need to pay for geo-redundancy
  #checkov:skip=CKV2_AZURE_1:Lab only, Microsoft-managed encryption is enough, no customer-managed key needed
  public_network_access           = "Disabled"
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false

  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_private_endpoint" "pvt-edp" {
  name                = "private-endpoint"
  location            = azurerm_resource_group.rg-w1-spokes.location
  resource_group_name = azurerm_resource_group.rg-w1-spokes.name
  subnet_id           = module.spokes["spoke1"].subnet_id["snet-pe"]


  private_service_connection {
    name                           = "str-privateserviceconnection"
    private_connection_resource_id = azurerm_storage_account.private-storage.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }


  private_dns_zone_group {
    name                 = "pvt-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.pvt-dns.id]
  }

}

resource "azurerm_private_dns_zone" "pvt-dns" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.rg-w1-hub.name
}

locals {
  pvt-dns-link = {
    to-hub = {
      virtual_network_id = module.hub.vnet_id
    }
    to-spoke1 = {
      virtual_network_id = module.spokes["spoke1"].vnet_id
    }
  }
}


resource "azurerm_private_dns_zone_virtual_network_link" "pvt-dns-vnet" {
  for_each = local.pvt-dns-link

  private_dns_zone_id = azurerm_private_dns_zone.pvt-dns.id
  virtual_network_id  = each.value.virtual_network_id
  name                = "pvt-dns-${each.key}"

}

//OnPrem

resource "azurerm_resource_group" "rg-w1-onprem" {
  name     = "rg-w1-onprem"
  location = "canadacentral"
}

