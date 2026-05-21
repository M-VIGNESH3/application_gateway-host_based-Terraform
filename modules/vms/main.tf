# ==============================================================
# NETWORK INTERFACES
# ==============================================================
resource "azurerm_network_interface" "nic" {
  for_each            = var.apps
  name                = "${each.key}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = var.backend_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

# ==============================================================
# LINUX VIRTUAL MACHINES
# ==============================================================
resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = var.apps
  name                = each.key
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size

  # Username = app name (fitness / organic)
  admin_username = each.key
  admin_password = var.admin_password

  # Password-only auth (no SSH keys)
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.nic[each.key].id
  ]

  source_image_reference {
    publisher = var.ubuntu_publisher
    offer     = var.ubuntu_offer
    sku       = var.ubuntu_sku
    version   = var.ubuntu_version
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  # Load the correct bootstrap script per VM name
  custom_data = base64encode(
    file("${path.module}/templates/${each.key}.sh")
  )
}