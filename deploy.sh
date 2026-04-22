#!/bin/bash

# Azure FastAPI Deployment Script
# This script automates the deployment of FastAPI app to Azure

set -e

echo "================================"
echo "Azure FastAPI Deployment Script"
echo "================================"
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print status
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check prerequisites
print_status "Checking prerequisites..."

if ! command -v az &> /dev/null; then
    print_error "Azure CLI not found. Install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

if ! command -v git &> /dev/null; then
    print_error "Git not found. Please install Git."
    exit 1
fi

if ! command -v python &> /dev/null; then
    print_error "Python not found. Please install Python 3.9+"
    exit 1
fi

print_status "All prerequisites met!"
echo ""

# Ask for configuration
read -p "Enter Azure Subscription ID: " SUBSCRIPTION_ID
read -p "Enter Resource Group name: " RESOURCE_GROUP
read -p "Enter App Service Plan name: " APP_PLAN
read -p "Enter Web App name (must be globally unique): " APP_NAME
read -p "Enter Azure region (default: eastus): " REGION
REGION=${REGION:-eastus}

print_status "Configuration:"
echo "  Subscription: $SUBSCRIPTION_ID"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  App Service Plan: $APP_PLAN"
echo "  Web App Name: $APP_NAME"
echo "  Region: $REGION"
echo ""

read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Deployment cancelled."
    exit 1
fi

echo ""

# Login to Azure
print_status "Logging in to Azure..."
az login

# Set subscription
print_status "Setting subscription..."
az account set --subscription "$SUBSCRIPTION_ID"

# Create resource group
print_status "Creating resource group: $RESOURCE_GROUP..."
if az group exists --name "$RESOURCE_GROUP" | grep -q true; then
    print_warning "Resource group already exists. Skipping creation."
else
    az group create --name "$RESOURCE_GROUP" --location "$REGION"
fi

# Create app service plan
print_status "Creating app service plan: $APP_PLAN..."
az appservice plan create \
    --name "$APP_PLAN" \
    --resource-group "$RESOURCE_GROUP" \
    --sku B1 \
    --is-linux

# Create web app
print_status "Creating web app: $APP_NAME..."
az webapp create \
    --resource-group "$RESOURCE_GROUP" \
    --plan "$APP_PLAN" \
    --name "$APP_NAME" \
    --runtime "PYTHON|3.9"

# Configure app settings
print_status "Configuring app settings..."
az webapp config appsettings set \
    --resource-group "$RESOURCE_GROUP" \
    --name "$APP_NAME" \
    --settings WEBSITES_PORT=8000 \
              SCM_DO_BUILD_DURING_DEPLOYMENT=true \
              ENVIRONMENT=production

# Configure local git deployment
print_status "Configuring git deployment..."
az webapp deployment source config-local-git \
    --resource-group "$RESOURCE_GROUP" \
    --name "$APP_NAME"

# Set deployment credentials
read -p "Enter deployment username: " DEPLOY_USER
read -sp "Enter deployment password: " DEPLOY_PASS
echo ""

az webapp deployment user set \
    --user-name "$DEPLOY_USER" \
    --password "$DEPLOY_PASS"

# Get git URL
GIT_URL=$(az webapp deployment source config-local-git \
    --resource-group "$RESOURCE_GROUP" \
    --name "$APP_NAME" \
    --query url --output tsv)

echo ""
print_status "Deployment completed successfully!"
echo ""
echo "Git URL for deployment:"
echo -e "${GREEN}$GIT_URL${NC}"
echo ""
echo "To deploy your code, run:"
echo -e "${GREEN}git remote add azure $GIT_URL${NC}"
echo -e "${GREEN}git push azure main${NC}"
echo ""
echo "Your app will be available at:"
echo -e "${GREEN}https://$APP_NAME.azurewebsites.net${NC}"
echo ""
print_status "Deployment setup complete!"
