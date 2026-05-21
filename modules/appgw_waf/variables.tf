variable "resource_group_name"  { type = string }
variable "location"             { type = string }
variable "project_name"         { type = string }
variable "appgw_subnet_id"      { type = string }
variable "fitness_private_ip"   { type = string }
variable "organic_private_ip"   { type = string }
variable "fitness_host"         { type = string }
variable "organic_host"         { type = string }

variable "waf_rule_set_type" {
  type    = string
  default = "OWASP"
}

variable "waf_rule_set_version" {
  type    = string
  default = "3.2"
}