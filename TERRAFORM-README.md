# Terraform Azure AKS - Proyecto DevOps

## 📁 Estructura del Proyecto
```
dia5/
└── terraform/
    ├── main.tf          # Recursos de infraestructura
    ├── variables.tf     # Variables configurables
    ├── tfplan           # Plan de ejecución (generado)
    └── .terraform/      # Dependencias (auto-generado)
```

## 🏗️ Recursos Creados

### 1. Resource Group
- **Nombre**: `rg-devops-dev`
- **Ubicación**: East US
- **Propósito**: Contenedor lógico para todos los recursos

### 2. Virtual Network
- **Nombre**: `vnet-devops-dev`
- **CIDR**: `10.0.0.0/16`
- **Subnet AKS**: `10.0.1.0/24`

### 3. Azure Kubernetes Service (AKS)
- **Nombre**: `aks-devops-dev`
- **Nodos**: 2x Standard_D2s_v3
- **OS Disk**: 30GB por nodo
- **Network Plugin**: Azure CNI
- **Identity**: SystemAssigned

### 4. Azure Container Registry (ACR)
- **SKU**: Basic
- **Admin enabled**: Yes
- **Integración**: AcrPull role → AKS

## 🚀 Comandos

### Inicializar Terraform
```bash
cd terraform
terraform init
```

### Validar código
```bash
terraform validate
```

### Ver plan (sin crear nada)
```bash
terraform plan
```

### Aplicar (crear recursos en Azure) ⚠️
```bash
# Requiere autenticación en Azure
az login
terraform apply
```

### Destruir todo
```bash
terraform destroy
```

## 📊 Outputs

Después de `terraform apply`, obtendrás:

- `resource_group_name` - Nombre del RG
- `aks_cluster_name` - Nombre del cluster
- `aks_fqdn` - URL del cluster
- `acr_login_server` - URL del registry
- `kube_config` - Config para kubectl (sensible)

## 💰 Estimación de Costos

| Recurso | Detalles | Costo/mes (USD) |
|---------|----------|----------------|
| AKS Nodes | 2x Standard_D2s_v3 | ~$140 |
| ACR | Basic tier | ~$5 |
| VNet | Standard | ~$0 |
| Load Balancer | Standard | ~$20 |
| **TOTAL** | | **~$165/mes** |

**Con Azure Free Trial**: $200 crédito = ~1 mes gratis

## 🔧 Variables Configurables
```hcl
# Cambiar en variables.tf o crear terraform.tfvars

location     = "East US"       # Región Azure
environment  = "dev"           # dev, staging, prod
node_count   = 2               # 1-10 nodos
vm_size      = "Standard_D2s_v3"  # Tamaño VM
```

## 🌐 Equivalencias AWS ↔ Azure

| Concepto | AWS | Azure |
|----------|-----|-------|
| Container Service | EKS | AKS |
| Container Registry | ECR | ACR |
| Virtual Network | VPC | VNet |
| Subnets | Subnets | Subnets |
| Identity | IAM Role | Managed Identity |
| Load Balancer | ELB/ALB | Azure Load Balancer |

## 📚 Para Aprender Más

- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure AKS Docs](https://docs.microsoft.com/azure/aks/)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/)

## ⚠️ Importante

- Este código NO crea recursos reales (solo con `terraform apply`)
- `terraform plan` solo MUESTRA qué se crearía
- Para uso real, necesitas autenticación Azure (`az login`)

## 🎯 Para Entrevistas

Mencionar:
- "Implementé IaC con Terraform para Azure"
- "Creé cluster AKS con networking completo"
- "Integré ACR usando role assignments"
- "Código versionado y documentado"

---

**Tiempo de desarrollo**: 30 minutos  
**Costo**: $0 (solo código, sin deploy)  
**Nivel**: Intermedio
