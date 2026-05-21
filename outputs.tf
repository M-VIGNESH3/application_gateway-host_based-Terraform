output "appgw_public_ip" {
  description = "Point your GoDaddy DNS A records (fitness + organic) to this IP"
  value       = module.appgw_waf.public_ip_address
}

output "fitness_private_ip" {
  description = "Private IP of fitness VM"
  value       = module.vms.private_ips["fitness"]
}

output "organic_private_ip" {
  description = "Private IP of organic VM"
  value       = module.vms.private_ips["organic"]
}