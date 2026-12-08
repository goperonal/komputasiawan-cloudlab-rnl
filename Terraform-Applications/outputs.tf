output "loadbalancer_public_ip" {
  description = "Alamat IP Publik Load Balancer HAProxy"
  value       = azurerm_public_ip.lb_pip.ip_address
}

output "wordpress_url" {
  description = "URL akses WordPress (Web Server 1)"
  value       = "http://${azurerm_public_ip.lb_pip.ip_address}/wordpress"
}

output "moodle_url" {
  description = "URL akses Moodle LMS (Web Server 2)"
  value       = "http://${azurerm_public_ip.lb_pip.ip_address}/moodle"
}
