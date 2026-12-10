output "vnet_id" {
  value = azurerm_virtual_network.VNet.id
}
output "vnet_name" {
  value = azurerm_virtual_network.VNet.name
}

output "subnet_id" {
  value = { for k, subnet in azurerm_subnet.subnet : k => subnet.id }
}
