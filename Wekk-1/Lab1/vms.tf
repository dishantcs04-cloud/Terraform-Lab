// One test VM per VNet. Each entry says which RG and which subnet the VM goes in.
locals {
  vms = {
    hub = {
      resource_group = azurerm_resource_group.rg-w1-hub.name
      subnet_id      = module.hub.subnet_id["snet-shared"]
    }
    spoke1 = {
      resource_group = azurerm_resource_group.rg-w1-spokes.name
      subnet_id      = module.spokes["spoke1"].subnet_id["snet-app"]
    }
    spoke2 = {
      resource_group = azurerm_resource_group.rg-w1-spokes.name
      subnet_id      = module.spokes["spoke2"].subnet_id["snet-app"]
    }
  }
}

// NIC: private IP only, no public IP
resource "azurerm_network_interface" "vm-nics" {
  for_each = local.vms

  name                = "nic-vm-${each.key}"
  location            = "canadacentral"
  resource_group_name = each.value.resource_group

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

// Ubuntu 24.04, B1s, SSH key only
resource "azurerm_linux_virtual_machine" "vms" {
  for_each = local.vms

  name                       = "vm-${each.key}"
  location                   = "canadacentral"
  resource_group_name        = each.value.resource_group
  size                       = "Standard_B2ats_v2"
  admin_username             = var.admin_username
  allow_extension_operations = false
  network_interface_ids      = [azurerm_network_interface.vm-nics[each.key].id]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}
