// Private IP of each VM, for the ping tests
output "vm_private_ips" {
  value = { for k, nic in azurerm_network_interface.vm-nics : "vm-${k}" => nic.private_ip_address }
}
