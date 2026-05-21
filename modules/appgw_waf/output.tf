output "public_ip_address" {
  description = "Application Gateway public IP - use this for GoDaddy DNS A records"
  value       = azurerm_public_ip.appgw_pip.ip_address
}

output "appgw_id" {
  description = "Application Gateway resource ID"
  value       = azurerm_application_gateway.appgw.id
}