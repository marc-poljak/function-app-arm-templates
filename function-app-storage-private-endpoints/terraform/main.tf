# Generate random string for unique resource names
resource "random_string" "unique" {
  length  = 13
  special = false
  upper   = false
}

# Local variables
locals {
  function_app_name            = var.function_app_name != "" ? var.function_app_name : "func-${random_string.unique.result}"
  function_app_plan_name       = var.function_app_plan_name != "" ? var.function_app_plan_name : "plan-${random_string.unique.result}"
  function_storage_account_name = var.function_storage_account_name != "" ? var.function_storage_account_name : "st${random_string.unique.result}"
  vnet_name                    = var.vnet_name != "" ? var.vnet_name : "vnet-${random_string.unique.result}"
  application_insights_name    = "appi-${random_string.unique.result}"
  function_content_share_name  = "function-content-share"
  is_reserved                  = var.function_plan_os == "Linux" ? true : false
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = local.vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_prefix]

  tags = var.tags
}

# Function App Subnet with delegation
resource "azurerm_subnet" "function_subnet" {
  name                 = var.function_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.function_subnet_address_prefix]

  delegation {
    name = "webapp-delegation"

    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

# Private Endpoint Subnet
resource "azurerm_subnet" "private_endpoint_subnet" {
  name                 = var.private_endpoint_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.private_endpoint_subnet_address_prefix]
}

# Storage Account
resource "azurerm_storage_account" "function_storage" {
  name                     = local.function_storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false

  network_rules {
    default_action = "Deny"
    bypass         = []
  }

  tags = var.tags
}

# File Share for Function Content
resource "azurerm_storage_share" "function_content" {
  name                 = local.function_content_share_name
  storage_account_name = azurerm_storage_account.function_storage.name
  quota                = 5120
}

# Private DNS Zones
resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone" "file" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone" "queue" {
  name                = "privatelink.queue.core.windows.net"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone" "table" {
  name                = "privatelink.table.core.windows.net"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# Virtual Network Links for Private DNS Zones
resource "azurerm_private_dns_zone_virtual_network_link" "blob_vnet_link" {
  name                  = "${azurerm_private_dns_zone.blob.name}-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "file_vnet_link" {
  name                  = "${azurerm_private_dns_zone.file.name}-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.file.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "queue_vnet_link" {
  name                  = "${azurerm_private_dns_zone.queue.name}-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.queue.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "table_vnet_link" {
  name                  = "${azurerm_private_dns_zone.table.name}-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.table.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = var.tags
}

# Private Endpoints for Storage Account
resource "azurerm_private_endpoint" "storage_blob" {
  name                = "${local.function_storage_account_name}-blob-private-endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "MyStorageBlobPrivateLinkConnection"
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "blobPrivateDnsZoneGroup"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }

  tags = var.tags
}

resource "azurerm_private_endpoint" "storage_file" {
  name                = "${local.function_storage_account_name}-file-private-endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "MyStorageFilePrivateLinkConnection"
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["file"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "filePrivateDnsZoneGroup"
    private_dns_zone_ids = [azurerm_private_dns_zone.file.id]
  }

  tags = var.tags
}

resource "azurerm_private_endpoint" "storage_queue" {
  name                = "${local.function_storage_account_name}-queue-private-endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "MyStorageQueuePrivateLinkConnection"
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["queue"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "queuePrivateDnsZoneGroup"
    private_dns_zone_ids = [azurerm_private_dns_zone.queue.id]
  }

  tags = var.tags
}

resource "azurerm_private_endpoint" "storage_table" {
  name                = "${local.function_storage_account_name}-table-private-endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "MyStorageTablePrivateLinkConnection"
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["table"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "tablePrivateDnsZoneGroup"
    private_dns_zone_ids = [azurerm_private_dns_zone.table.id]
  }

  tags = var.tags
}

# Application Insights
resource "azurerm_application_insights" "function_app_insights" {
  name                = local.application_insights_name
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"

  tags = var.tags
}

# App Service Plan (Elastic Premium)
resource "azurerm_service_plan" "function_app_plan" {
  name                = local.function_app_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.function_plan_os
  sku_name            = var.function_app_plan_sku

  maximum_elastic_worker_count = 20

  tags = var.tags
}

# Linux Function App
resource "azurerm_linux_function_app" "function_app_linux" {
  count = local.is_reserved ? 1 : 0

  name                       = local.function_app_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = azurerm_service_plan.function_app_plan.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key

  virtual_network_subnet_id = azurerm_subnet.function_subnet.id

  site_config {
    application_insights_key               = azurerm_application_insights.function_app_insights.instrumentation_key
    application_insights_connection_string = azurerm_application_insights.function_app_insights.connection_string
    vnet_route_all_enabled                 = true

    application_stack {
      dynamic "python" {
        for_each = var.function_worker_runtime == "python" ? [1] : []
        content {
          version = "3.9"
        }
      }

      dynamic "node" {
        for_each = var.function_worker_runtime == "node" ? [1] : []
        content {
          version = "18"
        }
      }

      dynamic "dotnet" {
        for_each = var.function_worker_runtime == "dotnet" ? [1] : []
        content {
          version = "6.0"
        }
      }

      dynamic "java" {
        for_each = var.function_worker_runtime == "java" ? [1] : []
        content {
          version = "11"
        }
      }
    }
  }

  app_settings = {
    "FUNCTIONS_EXTENSION_VERSION"              = "~4"
    "FUNCTIONS_WORKER_RUNTIME"                 = var.function_worker_runtime
    "WEBSITE_CONTENTOVERVNET"                  = "1"
    "WEBSITE_CONTENTSHARE"                     = local.function_content_share_name
    "WEBSITE_CONTENTAZUREFILECONNECTIONSTRING" = azurerm_storage_account.function_storage.primary_connection_string
  }

  depends_on = [
    azurerm_private_endpoint.storage_blob,
    azurerm_private_endpoint.storage_file,
    azurerm_private_endpoint.storage_queue,
    azurerm_private_endpoint.storage_table,
    azurerm_private_dns_zone_virtual_network_link.blob_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.file_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.queue_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.table_vnet_link,
    azurerm_storage_share.function_content
  ]

  tags = var.tags
}

# Windows Function App
resource "azurerm_windows_function_app" "function_app_windows" {
  count = local.is_reserved ? 0 : 1

  name                       = local.function_app_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = azurerm_service_plan.function_app_plan.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key

  virtual_network_subnet_id = azurerm_subnet.function_subnet.id

  site_config {
    application_insights_key               = azurerm_application_insights.function_app_insights.instrumentation_key
    application_insights_connection_string = azurerm_application_insights.function_app_insights.connection_string
    vnet_route_all_enabled                 = true

    application_stack {
      node_version              = var.function_worker_runtime == "node" ? "~18" : null
      dotnet_version            = var.function_worker_runtime == "dotnet" ? "v6.0" : null
      java_version              = var.function_worker_runtime == "java" ? "11" : null
      powershell_core_version   = var.function_worker_runtime == "powershell" ? "7" : null
      python_version            = null  # Python not supported on Windows Consumption
    }
  }

  app_settings = {
    "FUNCTIONS_EXTENSION_VERSION"              = "~4"
    "FUNCTIONS_WORKER_RUNTIME"                 = var.function_worker_runtime
    "WEBSITE_NODE_DEFAULT_VERSION"             = "~18"
    "WEBSITE_CONTENTOVERVNET"                  = "1"
    "WEBSITE_CONTENTSHARE"                     = local.function_content_share_name
    "WEBSITE_CONTENTAZUREFILECONNECTIONSTRING" = azurerm_storage_account.function_storage.primary_connection_string
  }

  depends_on = [
    azurerm_private_endpoint.storage_blob,
    azurerm_private_endpoint.storage_file,
    azurerm_private_endpoint.storage_queue,
    azurerm_private_endpoint.storage_table,
    azurerm_private_dns_zone_virtual_network_link.blob_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.file_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.queue_vnet_link,
    azurerm_private_dns_zone_virtual_network_link.table_vnet_link,
    azurerm_storage_share.function_content
  ]

  tags = var.tags
}
