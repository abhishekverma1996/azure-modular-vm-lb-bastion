# VM module — NIC + (optional public IP on vm1) + Linux VM
resource "azurerm_public_ip" "vm_pip" {
  # Sirf "vm1" ke liye public IP (demo: external access)
  for_each = {
    for k, v in var.vm_data : k => v
    if k == "vm1"
  }

  name                = "${each.key}-pip"
  location            = each.value.location
  resource_group_name = each.value.rg_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  for_each            = var.vm_data
  name                = "${each.key}-nic"
  location            = each.value.location
  resource_group_name = each.value.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = each.key == "vm1" ? azurerm_public_ip.vm_pip["vm1"].id : null
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = var.vm_data
  name                = each.key
  resource_group_name = each.value.rg_name
  location            = each.value.location
  size                = each.value.vm_size
  admin_username      = each.value.admin_username
  admin_password      = each.value.admin_password

  # Demo ke liye password auth on hai. Production me SSH key + disable_password_authentication=true
  disable_password_authentication = false

  network_interface_ids = [azurerm_network_interface.nic[each.key].id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
