# ==============================================================
# TERRAFORM + PROVIDER
# ==============================================================
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=3.80.0"
    }
  }
}

provider "azurerm" {
  features {}
  skip_provider_registration = true
}

# ==============================================================
# RESOURCE GROUP
# ==============================================================
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# ==============================================================
# NETWORK MODULE
# ==============================================================
module "network" {
  source = "./modules/network"

  resource_group_name   = azurerm_resource_group.rg.name
  location              = var.location
  project_name          = var.project_name
  vnet_address_space    = var.vnet_address_space
  appgw_subnet_prefix   = var.appgw_subnet_prefix
  backend_subnet_prefix = var.backend_subnet_prefix
}

# ==============================================================
# VMs MODULE
# ==============================================================
module "vms" {
  source = "./modules/vms"

  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  vm_size             = var.vm_size
  backend_subnet_id   = module.network.backend_subnet_id
  ubuntu_publisher    = var.ubuntu_publisher
  ubuntu_offer        = var.ubuntu_offer
  ubuntu_sku          = var.ubuntu_sku
  ubuntu_version      = var.ubuntu_version
  admin_password      = var.vm_password

  apps = {
    fitness = {
      host = var.fitness_host
    }
    organic = {
      host = var.organic_host
    }
  }
}

# ==============================================================
# APPLICATION GATEWAY + WAF MODULE
# ==============================================================
module "appgw_waf" {
  source = "./modules/appgw_waf"

  resource_group_name  = azurerm_resource_group.rg.name
  location             = var.location
  project_name         = var.project_name
  appgw_subnet_id      = module.network.appgw_subnet_id
  fitness_private_ip   = module.vms.private_ips["fitness"]
  organic_private_ip   = module.vms.private_ips["organic"]
  fitness_host         = var.fitness_host
  organic_host         = var.organic_host
  waf_rule_set_type    = "OWASP"
  waf_rule_set_version = "3.2"
}