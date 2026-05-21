# ==============================================================
# GENERAL
# ==============================================================
variable "location" {
  type    = string
  default = "Central India"
}

variable "resource_group_name" {
  type    = string
  default = "rg-smartpg"
}

variable "project_name" {
  type    = string
  default = "smartpg"
}

# ==============================================================
# DOMAIN / HOSTNAMES
# ==============================================================
variable "domain" {
  type    = string
  default = "smartpg.online"
}

variable "fitness_host" {
  type    = string
  default = "fitness.smartpg.online"
}

variable "organic_host" {
  type    = string
  default = "organic.smartpg.online"
}

# ==============================================================
# VM
# ==============================================================
variable "vm_size" {
  type    = string
  default = "Standard_D2ls_v5"
}

variable "vm_password" {
  type      = string
  sensitive = true
  default   = "Vignesh@8386"
}

# ==============================================================
# NETWORKING
# ==============================================================
variable "vnet_address_space" {
  type    = string
  default = "10.10.0.0/16"
}

variable "appgw_subnet_prefix" {
  type    = string
  default = "10.10.1.0/24"
}

variable "backend_subnet_prefix" {
  type    = string
  default = "10.10.2.0/24"
}

# ==============================================================
# UBUNTU IMAGE
# ==============================================================
variable "ubuntu_publisher" {
  type    = string
  default = "Canonical"
}

variable "ubuntu_offer" {
  type    = string
  default = "0001-com-ubuntu-server-jammy"
}

variable "ubuntu_sku" {
  type    = string
  default = "22_04-lts-gen2"
}

variable "ubuntu_version" {
  type    = string
  default = "latest"
}