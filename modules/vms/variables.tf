variable "resource_group_name" { type = string }
variable "location"            { type = string }
variable "vm_size"             { type = string }
variable "backend_subnet_id"   { type = string }

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "ubuntu_publisher" { type = string }
variable "ubuntu_offer"     { type = string }
variable "ubuntu_sku"       { type = string }
variable "ubuntu_version"   { type = string }

variable "apps" {
  description = "Map of app name => { host = hostname }"
  type = map(object({
    host = string
  }))
}