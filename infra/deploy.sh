#!/usr/bin/env bash
set -euo pipefail

# ── Colors ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ── Usage ───────────────────────────────────────────────────────────────────
usage() {
  cat <<EOF
Usage: $(basename "$0") -g <resource-group> -n <app-name> [-l <location>]

Deploy the application to Azure Container Apps.

Required:
  -g    Azure resource group name
  -n    Application name (used as prefix for all resources)

Optional:
  -l    Azure region (default: eastus2)
  -h    Show this help message

Example:
  $(basename "$0") -g my-rg -n myapp -l westus2
EOF
  exit 1
}

# ── Parse arguments ─────────────────────────────────────────────────────────
RG=""
APP_NAME=""
LOCATION="eastus2"

while getopts ":g:n:l:h" opt; do
  case $opt in
    g) RG="$OPTARG" ;;
    n) APP_NAME="$OPTARG" ;;
    l) LOCATION="$OPTARG" ;;
    h) usage ;;
    :) error "Option -$OPTARG requires an argument."; usage ;;
    *) error "Unknown option -$OPTARG"; usage ;;
  esac
done

if [[ -z "$RG" || -z "$APP_NAME" ]]; then
  error "Both -g (resource group) and -n (app name) are required."
  usage
fi

# ── Resolve paths ───────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# ── Pre-flight checks ──────────────────────────────────────────────────────
info "Checking Azure CLI login status..."
if ! az account show &>/dev/null; then
  error "Not logged in to Azure. Run 'az login' first."
  exit 1
fi
ACCOUNT=$(az account show --query name -o tsv)
success "Logged in to Azure subscription: $ACCOUNT"

IMAGE_TAG=$(git -C "$REPO_ROOT" rev-parse --short HEAD)
info "Image tag: $IMAGE_TAG"

# ── Step 1: Create resource group ───────────────────────────────────────────
info "Ensuring resource group '$RG' exists in '$LOCATION'..."
az group create --name "$RG" --location "$LOCATION" --output none
success "Resource group '$RG' ready."

# ── Step 2: Deploy Bicep ────────────────────────────────────────────────────
info "Deploying infrastructure via Bicep..."
DEPLOYMENT_OUTPUT=$(az deployment group create \
  --resource-group "$RG" \
  --template-file "$SCRIPT_DIR/main.bicep" \
  --parameters appName="$APP_NAME" location="$LOCATION" \
  --query properties.outputs -o json)

success "Bicep deployment complete."

# ── Step 3: Extract outputs ─────────────────────────────────────────────────
ACR_NAME=$(echo "$DEPLOYMENT_OUTPUT" | jq -r '.acrName.value')
ACR_LOGIN_SERVER=$(echo "$DEPLOYMENT_OUTPUT" | jq -r '.acrLoginServer.value')
API_URL=$(echo "$DEPLOYMENT_OUTPUT" | jq -r '.apiUrl.value // empty')
WEB_URL=$(echo "$DEPLOYMENT_OUTPUT" | jq -r '.webUrl.value // empty')

info "ACR Name:         $ACR_NAME"
info "ACR Login Server: $ACR_LOGIN_SERVER"

# ── Step 4: Build and push API image ────────────────────────────────────────
info "Building API image via ACR Tasks..."
az acr build \
  --registry "$ACR_NAME" \
  --image "api:$IMAGE_TAG" \
  --file "$REPO_ROOT/src/api/Dockerfile" \
  "$REPO_ROOT/src/api/"
success "API image pushed: $ACR_LOGIN_SERVER/api:$IMAGE_TAG"

# ── Step 5: Build and push Web image ────────────────────────────────────────
info "Building Web image via ACR Tasks..."
az acr build \
  --registry "$ACR_NAME" \
  --image "web:$IMAGE_TAG" \
  --file "$REPO_ROOT/src/web/Dockerfile" \
  "$REPO_ROOT/src/web/"
success "Web image pushed: $ACR_LOGIN_SERVER/web:$IMAGE_TAG"

# ── Step 6: Update container apps ───────────────────────────────────────────
info "Updating API container app..."
az containerapp update \
  --name "${APP_NAME}-api" \
  --resource-group "$RG" \
  --image "${ACR_LOGIN_SERVER}/api:${IMAGE_TAG}" \
  --output none
success "API container app updated."

info "Updating Web container app..."
az containerapp update \
  --name "${APP_NAME}-web" \
  --resource-group "$RG" \
  --image "${ACR_LOGIN_SERVER}/web:${IMAGE_TAG}" \
  --output none
success "Web container app updated."

# ── Step 7: Print deployed URLs ─────────────────────────────────────────────
if [[ -z "$API_URL" ]]; then
  API_URL=$(az containerapp show --name "${APP_NAME}-api" --resource-group "$RG" --query properties.configuration.ingress.fqdn -o tsv)
  API_URL="https://$API_URL"
fi
if [[ -z "$WEB_URL" ]]; then
  WEB_URL=$(az containerapp show --name "${APP_NAME}-web" --resource-group "$RG" --query properties.configuration.ingress.fqdn -o tsv)
  WEB_URL="https://$WEB_URL"
fi

echo ""
success "Deployment complete!"
echo -e "  ${GREEN}API:${NC} $API_URL"
echo -e "  ${GREEN}Web:${NC} $WEB_URL"
