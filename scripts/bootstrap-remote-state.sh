#!/usr/bin/env bash
# Azure Storage Account + container for terraform remote state.
set -euo pipefail

RG="${1:?resource group required}"
LOCATION="${2:?location required}"
STORAGE="${3:?storage account name required}"

az group create --name "$RG" --location "$LOCATION"
az storage account create --name "$STORAGE" --resource-group "$RG" \
  --location "$LOCATION" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false

CONN_STRING="$(az storage account show-connection-string --name "$STORAGE" --resource-group "$RG" -o tsv)"
az storage container create --name tfstate --connection-string "$CONN_STRING"
KEY="$(az storage account keys list --account-name "$STORAGE" --resource-group "$RG" --query "[0].value" -o tsv)"

echo
echo "==> GitHub Actions secrets =="
echo "TF_STATE_STORAGE_ACCOUNT=$STORAGE"
echo "TF_STATE_CONTAINER=tfstate"
echo "TF_STATE_ACCESS_KEY=$KEY"
