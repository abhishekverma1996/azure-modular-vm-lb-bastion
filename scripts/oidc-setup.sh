#!/usr/bin/env bash
# OIDC federated credentials — GitHub Actions Azure login bina secrets ke.
set -euo pipefail

OWNER="${1:?GitHub owner required}"
REPO="${2:?GitHub repository required}"

SP_NAME="gh-actions-${REPO//\//-}"
SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
TENANT_ID="$(az account show --query tenantId -o tsv)"

APP_ID="$(az ad sp create-for-rbac --name "$SP_NAME" --role Contributor \
  --scopes "/subscriptions/$SUBSCRIPTION_ID" --query appId -o tsv)"
echo "==> Service principal: $APP_ID"

for ENV in dev staging prod; do
  az ad app federated-credential create \
    --id "$APP_ID" \
    --parameters "{\"name\":\"${ENV}-environment\",\"issuer\":\"https://token.actions.githubusercontent.com\",\"subject\":\"repo:${OWNER}/${REPO}:environment:${ENV}\",\"description\":\"OIDC ${ENV}\",\"audiences\":[\"api://AzureADTokenExchange\"]}" >/dev/null
done

az ad app federated-credential create \
  --id "$APP_ID" \
  --parameters "{\"name\":\"main-branch\",\"issuer\":\"https://token.actions.githubusercontent.com\",\"subject\":\"repo:${OWNER}/${REPO}:ref:refs/heads/main\",\"description\":\"OIDC plan job\",\"audiences\":[\"api://AzureADTokenExchange\"]}" >/dev/null

echo
echo "==> Secrets to store =="
echo "AZURE_CLIENT_ID=$APP_ID"
echo "AZURE_TENANT_ID=$TENANT_ID"
echo "AZURE_SUBSCRIPTION_ID=$SUBSCRIPTION_ID"
