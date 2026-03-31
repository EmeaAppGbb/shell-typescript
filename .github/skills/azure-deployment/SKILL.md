---
name: azure-deployment
description: Deploy to Azure using az CLI, az acr build, and Bicep. Provision infrastructure, build container images remotely, deploy to Azure Container Apps, and run smoke tests. No azd, no local Docker daemon required.
---

# Azure Deployment (az CLI)

Deploy the application to Azure Container Apps using the Azure CLI. Container images are built remotely using Azure Container Registry tasks (`az acr build`) — no local Docker daemon needed.

## Prerequisites

- Azure CLI (`az`) installed and logged in
- An Azure subscription
- Contributor role on the target subscription or resource group

Verify with:
```bash
az account show   # confirm logged in
az --version      # confirm az CLI installed
```

## Architecture

```
┌─────────────┐     ┌──────────────────┐     ┌────────────────────┐
│  Git Repo   │────▶│  Azure Container  │────▶│  Container Apps     │
│  (source)   │     │  Registry (ACR)   │     │  Environment        │
│             │     │  az acr build     │     │  ┌───────┐ ┌─────┐ │
│ src/api/    │     │  (remote build)   │     │  │  API  │ │ Web │ │
│ src/web/    │     │                   │     │  └───────┘ └─────┘ │
└─────────────┘     └──────────────────┘     └────────────────────┘
```

## Deploy Script

Use the provided deploy script for the complete flow:

```bash
# First deployment (provisions infra + builds + deploys)
./infra/deploy.sh -g my-resource-group -n my-app -l eastus2

# Subsequent deployments (updates images only if infra exists)
./infra/deploy.sh -g my-resource-group -n my-app
```

## Manual Step-by-Step

### Step 1: Provision Infrastructure

```bash
RESOURCE_GROUP="my-rg"
APP_NAME="my-app"
LOCATION="eastus2"

az group create --name $RESOURCE_GROUP --location $LOCATION

az deployment group create \
  --resource-group $RESOURCE_GROUP \
  --template-file infra/main.bicep \
  --parameters appName=$APP_NAME location=$LOCATION
```

### Step 2: Build Container Images (Remote)

```bash
ACR_NAME=$(az deployment group show \
  --resource-group $RESOURCE_GROUP \
  --name main \
  --query properties.outputs.acrName.value -o tsv)

TAG=$(git rev-parse --short HEAD)

# Build API image remotely
az acr build \
  --registry $ACR_NAME \
  --image api:$TAG \
  --file src/api/Dockerfile \
  src/api/

# Build Web image remotely
az acr build \
  --registry $ACR_NAME \
  --image web:$TAG \
  --file src/web/Dockerfile \
  src/web/
```

### Step 3: Update Container Apps

```bash
ACR_LOGIN_SERVER=$(az deployment group show \
  --resource-group $RESOURCE_GROUP \
  --name main \
  --query properties.outputs.acrLoginServer.value -o tsv)

az containerapp update \
  --name ${APP_NAME}-api \
  --resource-group $RESOURCE_GROUP \
  --image ${ACR_LOGIN_SERVER}/api:$TAG

az containerapp update \
  --name ${APP_NAME}-web \
  --resource-group $RESOURCE_GROUP \
  --image ${ACR_LOGIN_SERVER}/web:$TAG
```

### Step 4: Verify Deployment

```bash
API_URL=$(az containerapp show \
  --name ${APP_NAME}-api \
  --resource-group $RESOURCE_GROUP \
  --query properties.configuration.ingress.fqdn -o tsv)

WEB_URL=$(az containerapp show \
  --name ${APP_NAME}-web \
  --resource-group $RESOURCE_GROUP \
  --query properties.configuration.ingress.fqdn -o tsv)

echo "API: https://$API_URL"
echo "Web: https://$WEB_URL"

# Health check
curl -sf "https://$API_URL/health" && echo "API healthy" || echo "API unhealthy"
```

### Step 5: Run Smoke Tests

```bash
PLAYWRIGHT_BASE_URL="https://$WEB_URL" npx playwright test --grep @smoke
```

## Teardown

```bash
./infra/teardown.sh -g my-resource-group
```

Or manually:
```bash
az group delete --name my-resource-group --yes --no-wait
```

## Troubleshooting

### Image build fails
```bash
# Check ACR build logs
az acr build --registry $ACR_NAME --image api:debug --file src/api/Dockerfile src/api/ --no-logs
az acr task logs --registry $ACR_NAME
```

### Container app not starting
```bash
# Check container app logs
az containerapp logs show --name ${APP_NAME}-api --resource-group $RESOURCE_GROUP --follow

# Check revision status
az containerapp revision list --name ${APP_NAME}-api --resource-group $RESOURCE_GROUP -o table
```

### Web app can't reach API
- Verify `NEXT_PUBLIC_API_URL` env var is set on the web container app
- Check that API ingress is set to `external`
- Verify API health endpoint responds

### Common az CLI errors
| Error | Fix |
|-------|-----|
| `Please run 'az login'` | Run `az login` or `az login --use-device-code` |
| `subscription not found` | Run `az account set --subscription <id>` |
| `ACR admin not enabled` | Bicep enables it; if manual: `az acr update --name $ACR --admin-enabled true` |

## Integration with spec2cloud Pipeline

This skill is invoked in **Phase 2, Step 4 (Verify & Ship)** for each increment:

1. Full regression test suite passes locally
2. Run `./infra/deploy.sh` to provision (first time) or update (subsequent)
3. Run smoke tests against deployed URLs
4. If smoke tests pass → increment is delivered
5. If smoke tests fail → diagnose using troubleshooting steps above
