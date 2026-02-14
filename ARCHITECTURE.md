# Arquitectura Azure AKS
```
┌─────────────────────────────────────────────────────────┐
│             AZURE SUBSCRIPTION                          │
│                                                          │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Resource Group: rg-devops-dev                     │ │
│  │                                                     │ │
│  │  ┌──────────────────────────────────────────────┐  │ │
│  │  │  Virtual Network: vnet-devops-dev            │  │ │
│  │  │  CIDR: 10.0.0.0/16                           │  │ │
│  │  │                                               │  │ │
│  │  │  ┌────────────────────────────────────────┐  │  │ │
│  │  │  │  Subnet: snet-aks                      │  │  │ │
│  │  │  │  CIDR: 10.0.1.0/24                     │  │  │ │
│  │  │  │                                         │  │  │ │
│  │  │  │  ┌──────────────────────────────────┐  │  │  │ │
│  │  │  │  │  AKS Cluster: aks-devops-dev     │  │  │  │ │
│  │  │  │  │                                   │  │  │  │ │
│  │  │  │  │  ┌──────────┐   ┌──────────┐     │  │  │  │ │
│  │  │  │  │  │  Node 1  │   │  Node 2  │     │  │  │  │ │
│  │  │  │  │  │ D2s_v3   │   │ D2s_v3   │     │  │  │  │ │
│  │  │  │  │  │ 2 vCPU   │   │ 2 vCPU   │     │  │  │  │ │
│  │  │  │  │  │ 8GB RAM  │   │ 8GB RAM  │     │  │  │  │ │
│  │  │  │  │  └──────────┘   └──────────┘     │  │  │  │ │
│  │  │  │  │                                   │  │  │  │ │
│  │  │  │  │  Identity: SystemAssigned         │  │  │  │ │
│  │  │  │  │  Network: Azure CNI               │  │  │  │ │
│  │  │  │  └──────────────────────────────────┘  │  │  │ │
│  │  │  └────────────────────────────────────────┘  │  │ │
│  │  └──────────────────────────────────────────────┘  │ │
│  │                                                     │ │
│  │  ┌──────────────────────────────────────────────┐  │ │
│  │  │  Azure Container Registry                    │  │ │
│  │  │  acrdevopsXXXXXXXX.azurecr.io                │  │ │
│  │  │                                               │  │ │
│  │  │  Images:                                      │  │ │
│  │  │  ├─ pepito-app:v1                            │  │ │
│  │  │  └─ nginx:latest                             │  │ │
│  │  │                                               │  │ │
│  │  │  Role: AcrPull ──────────┐                   │  │ │
│  │  └─────────────────────────────────────────────┘  │ │
│  │                              │                     │ │
│  │                              ▼                     │ │
│  │                    ┌──────────────────┐            │ │
│  │                    │ AKS pulls images │            │ │
│  │                    └──────────────────┘            │ │
│  └────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘

Flujo de Deployment:
1. Terraform crea Resource Group
2. Terraform crea VNet + Subnet
3. Terraform crea ACR
4. Terraform crea AKS con SystemAssigned identity
5. Terraform asigna rol AcrPull (AKS → ACR)
6. kubectl configura conexión a AKS
7. Deploy YAML → AKS pull images desde ACR
8. Load Balancer expone servicios
```

## Componentes Clave

### Resource Group
Contenedor lógico que agrupa todos los recursos relacionados

### Virtual Network (VNet)
Red virtual privada aislada en Azure

### Subnet
Segmento de la VNet dedicado al cluster AKS

### AKS (Azure Kubernetes Service)
Kubernetes managed service - Microsoft gestiona el control plane

### ACR (Azure Container Registry)
Registry privado para almacenar imágenes Docker

### Managed Identity
Autenticación automática entre servicios Azure (sin passwords)

### Role Assignment
Permisos que permiten a AKS descargar imágenes de ACR

## Ventajas de esta arquitectura

✅ **Seguridad**: Registry privado, red aislada  
✅ **Escalabilidad**: Fácil aumentar nodos  
✅ **Managed**: Microsoft gestiona updates, HA  
✅ **IaC**: Todo en código, reproducible  
✅ **Cost-effective**: Solo pagas por nodos, no control plane
