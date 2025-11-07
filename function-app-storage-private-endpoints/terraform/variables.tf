variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The location into which the resources should be deployed"
  type        = string
  default     = "East US"
}

variable "function_app_name" {
  description = "The name of the Azure Function app"
  type        = string
  default     = ""
}

variable "function_worker_runtime" {
  description = "The language worker runtime to load in the function app"
  type        = string
  default     = "node"
  validation {
    condition     = contains(["dotnet", "node", "python", "java"], var.function_worker_runtime)
    error_message = "The function_worker_runtime must be one of: dotnet, node, python, java."
  }
}

variable "function_plan_os" {
  description = "Specifies the OS used for the Azure Function hosting plan"
  type        = string
  default     = "Windows"
  validation {
    condition     = contains(["Windows", "Linux"], var.function_plan_os)
    error_message = "The function_plan_os must be either Windows or Linux."
  }
}

variable "function_app_plan_sku" {
  description = "Specifies the Azure Function hosting plan SKU"
  type        = string
  default     = "EP1"
  validation {
    condition     = contains(["EP1", "EP2", "EP3"], var.function_app_plan_sku)
    error_message = "The function_app_plan_sku must be one of: EP1, EP2, EP3."
  }
}

variable "function_app_plan_name" {
  description = "The name of the Azure Function hosting plan"
  type        = string
  default     = ""
}

variable "function_storage_account_name" {
  description = "The name of the backend Azure storage account used by the Azure Function app (3-24 lowercase alphanumeric characters)"
  type        = string
  default     = ""
  validation {
    condition     = var.function_storage_account_name == "" || (length(var.function_storage_account_name) >= 3 && length(var.function_storage_account_name) <= 24 && can(regex("^[a-z0-9]+$", var.function_storage_account_name)))
    error_message = "Storage account name must be between 3 and 24 characters, and can only contain lowercase letters and numbers."
  }
}

variable "vnet_name" {
  description = "The name of the virtual network for virtual network integration"
  type        = string
  default     = ""
}

variable "function_subnet_name" {
  description = "The name of the virtual network subnet to be associated with the Azure Function app"
  type        = string
  default     = "snet-func"
}

variable "private_endpoint_subnet_name" {
  description = "The name of the virtual network subnet used for allocating IP addresses for private endpoints"
  type        = string
  default     = "snet-pe"
}

variable "vnet_address_prefix" {
  description = "The IP address space used for the virtual network"
  type        = string
  default     = "10.100.0.0/16"
}

variable "function_subnet_address_prefix" {
  description = "The IP address space used for the Azure Function integration subnet"
  type        = string
  default     = "10.100.0.0/24"
}

variable "private_endpoint_subnet_address_prefix" {
  description = "The IP address space used for the private endpoints"
  type        = string
  default     = "10.100.1.0/24"
}

variable "linux_fx_version" {
  description = "Only required for Linux app to represent runtime stack in the format of 'runtime|runtimeVersion'. For example: 'PYTHON|3.9'"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
