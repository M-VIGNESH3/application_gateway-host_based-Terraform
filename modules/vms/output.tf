output "private_ips" {
  description = "Private IPs of each VM keyed by app name"
  value = {
    for k, nic in azurerm_network_interface.nic :
    k => nic.private_ip_address
  }
}