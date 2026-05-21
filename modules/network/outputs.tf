output "appgw_subnet_id" {
  value = azurerm_subnet.appgw.id
}

output "backend_subnet_id" {
  value = azurerm_subnet.backend.id
}

output "nat_public_ip" {
  value = azurerm_public_ip.nat_pip.ip_address
}