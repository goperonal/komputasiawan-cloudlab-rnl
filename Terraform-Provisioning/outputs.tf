output "resource_group_name" {
  description = "Nama Resource Group yang dibuat"
  value       = azurerm_resource_group.rg.name
}

output "loadbalancer_public_ip" {
  description = "Alamat IP Publik Load Balancer HAProxy"
  value       = azurerm_public_ip.lb_pip.ip_address
}

output "web1_private_ip" {
  description = "Alamat IP Private Web Server 1"
  value       = azurerm_network_interface.web1_nic.private_ip_address
}

output "web2_private_ip" {
  description = "Alamat IP Private Web Server 2"
  value       = azurerm_network_interface.web2_nic.private_ip_address
}

output "loadbalancer_url" {
  description = "URL akses web melalui Load Balancer"
  value       = "http://${azurerm_public_ip.lb_pip.ip_address}"
}
