#!/bin/bash
# ==============================================================================
# Script Modern: Integrasi AKS (Azure Kubernetes Service) dengan ACR via Managed Identity
# ==============================================================================
# Metode ini menggantikan penggunaan Service Principal manual yang rumit & usang.
# Cukup jalankan perintah 'az aks update --attach-acr' di bawah ini.

# Konfigurasi variabel Anda:
RESOURCE_GROUP="myResourceGroup"
AKS_CLUSTER_NAME="myAKSCluster"
ACR_NAME="myContainerRegistry"

echo "Menghubungkan AKS cluster '$AKS_CLUSTER_NAME' ke ACR '$ACR_NAME'..."

az aks update \
  --resource-group "$RESOURCE_GROUP" \
  --name "$AKS_CLUSTER_NAME" \
  --attach-acr "$ACR_NAME"

echo "Selesai! AKS sekarang memiliki izin 'AcrPull' secara otomatis melalui Managed Identity."
