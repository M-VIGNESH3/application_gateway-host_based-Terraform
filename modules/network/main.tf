# ==============================================================
# VIRTUAL NETWORK
# ==============================================================
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.project_name}-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_space]
}

# ==============================================================
# SUBNETS
# ==============================================================
resource "azurerm_subnet" "appgw" {
  name                 = "snet-appgateway"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.appgw_subnet_prefix]
}

resource "azurerm_subnet" "backend" {
  name                 = "snet-backend"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.backend_subnet_prefix]
}

# ==============================================================
# NSG - APPLICATION GATEWAY SUBNET
# ==============================================================
resource "azurerm_network_security_group" "nsg_appgw" {
  name                = "${var.project_name}-nsg-appgw"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_rule" "appgw_allow_http" {
  name                        = "allow-http-in"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_appgw.name
}

resource "azurerm_network_security_rule" "appgw_allow_https" {
  name                        = "allow-https-in"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_appgw.name
}

resource "azurerm_network_security_rule" "appgw_allow_gateway_manager" {
  name                        = "allow-gatewaymanager"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "65200-65535"
  source_address_prefix       = "GatewayManager"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_appgw.name
}

resource "azurerm_network_security_rule" "appgw_allow_azure_lb" {
  name                        = "allow-azureloadbalancer"
  priority                    = 130
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "AzureLoadBalancer"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_appgw.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_appgw" {
  subnet_id                 = azurerm_subnet.appgw.id
  network_security_group_id = azurerm_network_security_group.nsg_appgw.id
}

# ==============================================================
# NSG - BACKEND SUBNET
# ==============================================================
resource "azurerm_network_security_group" "nsg_backend" {
  name                = "${var.project_name}-nsg-backend"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_rule" "backend_allow_http_from_appgw" {
  name                        = "allow-http-from-appgw"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = var.appgw_subnet_prefix
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_backend.name
}

resource "azurerm_network_security_rule" "backend_allow_ssh" {
  name                        = "allow-ssh-all"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "0.0.0.0/0"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_backend.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_backend" {
  subnet_id                 = azurerm_subnet.backend.id
  network_security_group_id = azurerm_network_security_group.nsg_backend.id
}

# ==============================================================
# NAT GATEWAY (for backend VMs outbound internet - apt-get)
# ==============================================================
resource "azurerm_public_ip" "nat_pip" {
  name                = "${var.project_name}-nat-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "nat" {
  name                    = "${var.project_name}-nat"
  location                = var.location
  resource_group_name     = var.resource_group_name
  idle_timeout_in_minutes = 4
  sku_name                = "Standard"
}

# Associate Public IP to NAT Gateway (correct way in azurerm v3+)
resource "azurerm_nat_gateway_public_ip_association" "nat_pip_assoc" {
  nat_gateway_id       = azurerm_nat_gateway.nat.id
  public_ip_address_id = azurerm_public_ip.nat_pip.id
}

# Associate NAT Gateway to backend subnet
resource "azurerm_subnet_nat_gateway_association" "nat_backend_assoc" {
  subnet_id      = azurerm_subnet.backend.id
  nat_gateway_id = azurerm_nat_gateway.nat.id
}