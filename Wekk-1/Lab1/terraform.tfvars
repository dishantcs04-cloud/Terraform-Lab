spokes = {
  "spoke1" = {
    addressSpace = ["10.1.0.0/16"]
    subnets = {
      "snet-app" = "10.1.1.0/24"
      "snet-pe"  = "10.1.2.0/24"
    }
  }
  "spoke2" = {
    addressSpace = ["10.2.0.0/16"]
    subnets = {
      "snet-app" = "10.2.1.0/24"
    }
  }
}

hub = {
  addressSpace = ["10.0.0.0/16"]
  subnets = {
    "GatewaySubnet" = "10.0.0.0/27"
    "snet-shared"   = "10.0.1.0/24"
  }
}

onprem = {
  addressSpace = ["192.168.0.0/16"]
  subnets = {
    "GatewaySubnet" = "192.168.0.0/27"
    "snet-servers"  = "192.168.1.0/24"
  }
}



# Inbound rules for nsg-spoke1-app. The key is the rule name in Azure.
# Only values that differ between rules live here.
security_rules = {
  AllowICMP = {
    priority               = 100
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Icmp"
    destination_port_range = "*"
    source_address_prefix  = "10.0.1.0/24" # hub snet-shared
  }
  AllowTCP80 = {
    priority               = 110
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    destination_port_range = "80"
    source_address_prefix  = "10.0.1.0/24" # hub snet-shared
  }
  DenyAll = {
    priority               = 4000
    direction              = "Inbound"
    access                 = "Deny"
    protocol               = "*"
    destination_port_range = "*"
    source_address_prefix  = "VirtualNetwork" # service tag
  }
}