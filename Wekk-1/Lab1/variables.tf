variable "spokes" {
  type = map(object({
    addressSpace = list(string)
    subnets      = map(string)
  }))
}

variable "hub" {
  type = object({
    addressSpace = list(string)
    subnets      = map(string)
  })
}

variable "onprem" {
  type = object({
    addressSpace = list(string)
    subnets      = map(string)
  })
}

// NSG rules for nsg-spoke1-app. Map key = rule name.
variable "security_rules" {
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    destination_port_range = string
    source_address_prefix  = string
  }))
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "vpn_shared_key" {
  type      = string
  sensitive = true
}