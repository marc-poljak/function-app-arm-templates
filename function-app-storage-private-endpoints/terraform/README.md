# Azure Function App with Storage Private Endpoints - Terraform

This Terraform configuration deploys an Azure Function App that communicates with Azure Storage over private endpoints, providing a secure, network-isolated architecture.

## Architecture

This deployment creates:

- **Virtual Network** with two subnets:
  - Function App subnet (with delegation to Microsoft.Web/serverFarms)
  - Private Endpoint subnet
- **Storage Account** with:
  - Public network access disabled
  - Private endpoints for Blob, File, Queue, and Table services
- **Private DNS Zones** for storage services:
  - privatelink.blob.core.windows.net
  - privatelink.file.core.windows.net
  - privatelink.queue.core.windows.net
  - privatelink.table.core.windows.net
- **Azure Function App** on Elastic Premium Plan with VNet integration
- **Application Insights** for monitoring

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated
- An Azure subscription
- Appropriate permissions to create resources in Azure

## Getting Started

### 1. Authentication

Authenticate with Azure using Azure CLI:

```bash
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

### 2. Create a Resource Group

Before deploying, create a resource group:

```bash
az group create --name rg-function-app-demo --location eastus
```

### 3. Configure Variables

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your desired values. At minimum, set:

```hcl
resource_group_name = "rg-function-app-demo"
location            = "eastus"
```

### 4. Initialize Terraform

Initialize the Terraform working directory:

```bash
terraform init
```

### 5. Plan the Deployment

Review the planned changes:

```bash
terraform plan
```

### 6. Deploy

Apply the configuration:

```bash
terraform apply
```

Type `yes` when prompted to confirm the deployment.

## Configuration Variables

### Required Variables

| Variable | Description | Type |
|----------|-------------|------|
| `resource_group_name` | Name of the Azure resource group | string |

### Optional Variables

| Variable | Description | Default | Type |
|----------|-------------|---------|------|
| `location` | Azure region for deployment | "East US" | string |
| `function_app_name` | Name of the Function App | Auto-generated | string |
| `function_worker_runtime` | Runtime stack (dotnet, node, python, java) | "node" | string |
| `function_plan_os` | OS type (Windows, Linux) | "Windows" | string |
| `function_app_plan_sku` | SKU for Premium plan (EP1, EP2, EP3) | "EP1" | string |
| `function_app_plan_name` | Name of the App Service Plan | Auto-generated | string |
| `function_storage_account_name` | Storage account name (3-24 lowercase alphanumeric) | Auto-generated | string |
| `vnet_name` | Virtual Network name | Auto-generated | string |
| `vnet_address_prefix` | VNet address space | "10.100.0.0/16" | string |
| `function_subnet_name` | Function subnet name | "snet-func" | string |
| `function_subnet_address_prefix` | Function subnet address space | "10.100.0.0/24" | string |
| `private_endpoint_subnet_name` | Private endpoint subnet name | "snet-pe" | string |
| `private_endpoint_subnet_address_prefix` | Private endpoint subnet address space | "10.100.1.0/24" | string |
| `linux_fx_version` | Linux runtime version (e.g., "PYTHON\|3.9") | "" | string |
| `tags` | Tags to apply to resources | {} | map(string) |

## Outputs

After deployment, Terraform outputs important information:

- `function_app_name` - The name of the deployed Function App
- `function_app_default_hostname` - The default hostname of the Function App
- `storage_account_name` - The name of the Storage Account
- `virtual_network_name` - The name of the Virtual Network
- Private endpoint IP addresses for all storage services
- Application Insights details (instrumentation key is sensitive)

View outputs:

```bash
terraform output
```

View sensitive outputs:

```bash
terraform output application_insights_instrumentation_key
```

## Runtime Configuration Examples

### Node.js on Windows

```hcl
function_worker_runtime = "node"
function_plan_os        = "Windows"
```

### Python on Linux

```hcl
function_worker_runtime = "python"
function_plan_os        = "Linux"
linux_fx_version        = "PYTHON|3.9"
```

### .NET on Windows

```hcl
function_worker_runtime = "dotnet"
function_plan_os        = "Windows"
```

### Java on Linux

```hcl
function_worker_runtime = "java"
function_plan_os        = "Linux"
linux_fx_version        = "JAVA|11"
```

## Important Notes

### Storage Access

The storage account is configured with:
- Public network access **disabled**
- Network ACLs set to **deny** all traffic by default
- Access only through private endpoints

This means:
- You **cannot** access storage data through the Azure Portal by default
- You **cannot** use Storage Explorer without VNet connectivity
- The Function App accesses storage through the private endpoints over the VNet

### Accessing Storage Data

To access storage data, you can:

1. **Connect from within the VNet** using a VM or Azure Bastion
2. **Modify network rules** to allow your IP address:
   ```bash
   az storage account network-rule add \
     --resource-group rg-function-app-demo \
     --account-name <storage-account-name> \
     --ip-address <your-ip-address>
   ```
3. **Use VPN or ExpressRoute** to connect to the VNet

### VNet Integration

The Function App uses:
- **VNet Integration** via the function subnet (delegated to Microsoft.Web/serverFarms)
- **WEBSITE_VNET_ROUTE_ALL=1** to route all outbound traffic through the VNet
- **WEBSITE_CONTENTOVERVNET=1** to access file share content over VNet

## Cleanup

To destroy all resources created by this configuration:

```bash
terraform destroy
```

Type `yes` when prompted to confirm.

## Troubleshooting

### Storage Connection Issues

If the Function App has trouble connecting to storage:

1. Verify all private endpoints are created and healthy
2. Check that DNS resolution points to private IPs
3. Ensure VNet integration is properly configured
4. Review Application Insights logs for connection errors

### Deployment Errors

Common issues:

- **Storage account name conflict**: Storage account names must be globally unique. Let Terraform auto-generate the name or choose a unique name.
- **Quota limits**: Ensure your subscription has capacity for Premium Function Plans.
- **Region availability**: Not all SKUs are available in all regions.

## Additional Resources

- [Azure Functions Networking Options](https://docs.microsoft.com/en-us/azure/azure-functions/functions-networking-options)
- [Azure Functions Premium Plan](https://docs.microsoft.com/azure/azure-functions/functions-premium-plan)
- [Private Endpoints for Azure Storage](https://docs.microsoft.com/azure/storage/common/storage-private-endpoints)
- [Terraform AzureRM Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

## License

This sample is provided as-is under the MIT license. See the repository root for license details.
