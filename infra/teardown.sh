#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

usage() {
  cat <<EOF
Usage: $(basename "$0") -g <resource-group>

Delete the Azure resource group and all resources within it.

Required:
  -g    Azure resource group name

Optional:
  -h    Show this help message

Example:
  $(basename "$0") -g my-rg
EOF
  exit 1
}

RG=""

while getopts ":g:h" opt; do
  case $opt in
    g) RG="$OPTARG" ;;
    h) usage ;;
    :) error "Option -$OPTARG requires an argument."; usage ;;
    *) error "Unknown option -$OPTARG"; usage ;;
  esac
done

if [[ -z "$RG" ]]; then
  error "Resource group (-g) is required."
  usage
fi

info "Checking Azure CLI login status..."
if ! az account show &>/dev/null; then
  error "Not logged in to Azure. Run 'az login' first."
  exit 1
fi

warn "Deleting resource group '$RG' and ALL resources within it..."
az group delete --name "$RG" --yes --no-wait
success "Resource group deletion initiated (running asynchronously)."
info "Use 'az group show -n $RG' to check status."
