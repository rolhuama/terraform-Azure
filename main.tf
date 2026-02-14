# ═══════════════════════════════════════════════════════
# TERRAFORM AZURE AKS - INFRAESTRUCTURA COMPLETA
# ═══════════════════════════════════════════════════════

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  # skip_provider_registration = true  # Descomentar si tienes permisos limitados
}

# ═══════════════════════════════════════════════════════
# RESOURCE GROUP
# ═══════════════════════════════════════════════════════

resource "azurerm_resource_group" "main" {
  name     = "rg-devops-${var.environment}"
  location = var.location
  
  tags = {
    Environment = var.environment
    Project     = "DevOps-Training"
    ManagedBy   = "Terraform"
    Owner       = "DevOps-Team"
  }
}

# ═══════════════════════════════════════════════════════
# NETWORKING
# ═══════════════════════════════════════════════════════

resource "azurerm_virtual_network" "main" {
  name                = "vnet-devops-${var.environment}"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  
  tags = {
    Environment = var.environment
  }
}

resource "azurerm_subnet" "aks" {
  name                 = "snet-aks"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

# ═══════════════════════════════════════════════════════
# AZURE CONTAINER REGISTRY
# ═══════════════════════════════════════════════════════

resource "random_string" "acr_suffix" {
  length  = 8
  special = false
  upper   = false
  numeric = true
}

resource "azurerm_container_registry" "acr" {
  name                = "acrdevops${random_string.acr_suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = true
  
  tags = {
    Environment = var.environment
  }
}

# ═══════════════════════════════════════════════════════
# AZURE KUBERNETES SERVICE (AKS)
# ═══════════════════════════════════════════════════════

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-devops-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "aks-devops-${var.environment}"
  
  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.vm_size
    vnet_subnet_id  = azurerm_subnet.aks.id
    os_disk_size_gb = 30
  }
  
  identity {
    type = "SystemAssigned"
  }
  
  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
    service_cidr      = "10.1.0.0/16"
    dns_service_ip    = "10.1.0.10"
  }
  
  tags = {
    Environment = var.environment
  }
}

# ═══════════════════════════════════════════════════════
# ROLE ASSIGNMENT (AKS → ACR)
# ═══════════════════════════════════════════════════════

resource "azurerm_role_assignment" "acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}

# ═══════════════════════════════════════════════════════
# OUTPUTS
# ═══════════════════════════════════════════════════════

output "resource_group_name" {
  description = "Nombre del Resource Group"
  value       = azurerm_resource_group.main.name
}

output "aks_cluster_name" {
  description = "Nombre del cluster AKS"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_fqdn" {
  description = "FQDN del cluster AKS"
  value       = azurerm_kubernetes_cluster.aks.fqdn
}

output "acr_login_server" {
  description = "Login server del Container Registry"
  value       = azurerm_container_registry.acr.login_server
}

output "acr_admin_username" {
  description = "Usuario admin del ACR"
  value       = azurerm_container_registry.acr.admin_username
  sensitive   = true
}

output "kube_config" {
  description = "Configuración de kubectl"
  value       = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive   = true
}
