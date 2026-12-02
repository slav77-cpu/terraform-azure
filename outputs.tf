output "app_url" {
  description = "Адресът, на който работи приложението"
  value       = "https://${azurerm_linux_web_app.app.default_hostname}"
}

output "outbound_ip_addresses" {
  description = "Изходящите адреси на приложението"
  value       = azurerm_linux_web_app.app.outbound_ip_addresses
}
