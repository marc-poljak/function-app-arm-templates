output "function_app_name" {
  description = "The name of the deployed Function App"
  value       = local.function_app_name
}

output "function_app_id" {
  description = "The ID of the deployed Function App"
  value       = local.is_reserved ? azurerm_linux_function_app.function_app_linux[0].id : azurerm_windows_function_app.function_app_windows[0].id
}

output "function_app_default_hostname" {
  description = "The default hostname of the Function App"
  value       = local.is_reserved ? azurerm_linux_function_app.function_app_linux[0].default_hostname : azurerm_windows_function_app.function_app_windows[0].default_hostname
}

output "function_app_outbound_ip_addresses" {
  description = "The outbound IP addresses of the Function App"
  value       = local.is_reserved ? azurerm_linux_function_app.function_app_linux[0].outbound_ip_addresses : azurerm_windows_function_app.function_app_windows[0].outbound_ip_addresses
}

output "storage_account_name" {
  description = "The name of the Storage Account"
  value       = azurerm_storage_account.function_storage.name
}

output "storage_account_id" {
  description = "The ID of the Storage Account"
  value       = azurerm_storage_account.function_storage.id
}

output "application_insights_name" {
  description = "The name of the Application Insights instance"
  value       = azurerm_application_insights.function_app_insights.name
}

output "application_insights_instrumentation_key" {
  description = "The instrumentation key for Application Insights"
  value       = azurerm_application_insights.function_app_insights.instrumentation_key
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "The connection string for Application Insights"
  value       = azurerm_application_insights.function_app_insights.connection_string
  sensitive   = true
}

output "virtual_network_name" {
  description = "The name of the Virtual Network"
  value       = azurerm_virtual_network.vnet.name
}

output "virtual_network_id" {
  description = "The ID of the Virtual Network"
  value       = azurerm_virtual_network.vnet.id
}

output "function_subnet_id" {
  description = "The ID of the Function App subnet"
  value       = azurerm_subnet.function_subnet.id
}

output "private_endpoint_subnet_id" {
  description = "The ID of the Private Endpoint subnet"
  value       = azurerm_subnet.private_endpoint_subnet.id
}

output "private_endpoint_blob_ip" {
  description = "The private IP address of the blob storage private endpoint"
  value       = azurerm_private_endpoint.storage_blob.private_service_connection[0].private_ip_address
}

output "private_endpoint_file_ip" {
  description = "The private IP address of the file storage private endpoint"
  value       = azurerm_private_endpoint.storage_file.private_service_connection[0].private_ip_address
}

output "private_endpoint_queue_ip" {
  description = "The private IP address of the queue storage private endpoint"
  value       = azurerm_private_endpoint.storage_queue.private_service_connection[0].private_ip_address
}

output "private_endpoint_table_ip" {
  description = "The private IP address of the table storage private endpoint"
  value       = azurerm_private_endpoint.storage_table.private_service_connection[0].private_ip_address
}

output "app_service_plan_id" {
  description = "The ID of the App Service Plan"
  value       = azurerm_service_plan.function_app_plan.id
}
