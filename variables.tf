# ═══════════════════════════════════════════════════════
# VARIABLES
# ═══════════════════════════════════════════════════════

variable "location" {
  description = "Azure region donde crear los recursos"
  type        = string
  default     = "East US"
}

variable "environment" {
  description = "Nombre del ambiente (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "node_count" {
  description = "Número de nodos en el cluster AKS"
  type        = number
  default     = 2
  
  validation {
    condition     = var.node_count >= 1 && var.node_count <= 10
    error_message = "El número de nodos debe estar entre 1 y 10"
  }
}

variable "vm_size" {
  description = "Tamaño de las VMs para los nodos AKS"
  type        = string
  default     = "Standard_D2s_v3"
}
