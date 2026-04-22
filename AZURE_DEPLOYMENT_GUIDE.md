# Azure App Services Deployment Guide for FastAPI

This guide provides step-by-step instructions to deploy the FastAPI application to Azure App Services.

## Prerequisites

Before getting started, ensure you have:
- An active Azure subscription
- Azure CLI installed ([Download](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli))
- Git installed
- Python 3.9+ installed locally
- VS Code or preferred code editor

## Step 1: Prepare Your Local Environment

### 1.1 Clone/Navigate to Project
```bash
cd AzureWebApp
```

### 1.2 Create Virtual Environment
```bash
# Windows
python -m venv venv
venv\Scripts\activate

# macOS/Linux
python -m venv venv
source venv/bin/activate
```

### 1.3 Install Dependencies
```bash
pip install -r requirements.txt
```

### 1.4 Test Locally
```bash
python main.py
```
Visit `http://localhost:8000` to verify the app works.

---

## Step 2: Initialize Git Repository

### 2.1 Initialize Git
```bash
git init
git add .
git commit -m "Initial commit: FastAPI app ready for Azure deployment"
```

### 2.2 Create GitHub/Azure Repos Account
If you don't have one, create:
- **GitHub**: https://github.com (recommended)
- **Azure Repos**: Part of Azure DevOps

### 2.3 Push to Remote Repository
```bash
# For GitHub
git remote add origin https://github.com/YOUR_USERNAME/AzureWebApp.git
git branch -M main
git push -u origin main

# OR for Azure Repos
git remote add origin https://dev.azure.com/YOUR_ORG/YOUR_PROJECT/_git/AzureWebApp
git push -u origin main
```

---

## Step 3: Create Azure App Service

### Option A: Using Azure CLI (Recommended)

#### 3.1 Login to Azure
```bash
az login
```
This opens a browser for authentication.

#### 3.2 Create Resource Group
```bash
az group create \
  --name myResourceGroup \
  --location eastus
```

#### 3.3 Create App Service Plan
```bash
az appservice plan create \
  --name myAppServicePlan \
  --resource-group myResourceGroup \
  --sku B1 \
  --is-linux
```

**SKU Options:**
- `B1`: Basic tier ($50/month, 1 core, 1.75 GB RAM)
- `B2`: Basic tier ($100/month, 2 cores, 3.5 GB RAM)
- `F1`: Free tier (limited, for development only)

#### 3.4 Create Web App
```bash
az webapp create \
  --resource-group myResourceGroup \
  --plan myAppServicePlan \
  --name myFastAPIApp \
  --runtime "PYTHON|3.9"
```

Replace `myFastAPIApp` with your unique app name (must be globally unique).

#### 3.5 Configure Python Runtime
```bash
az webapp config appsettings set \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --settings WEBSITES_PORT=8000 \
            SCM_DO_BUILD_DURING_DEPLOYMENT=true
```

### Option B: Using Azure Portal

1. Go to [Azure Portal](https://portal.azure.com/)
2. Click "Create a resource"
3. Search for "App Service"
4. Click "Create"
5. Fill in:
   - **Resource Group**: Create new
   - **Name**: `myFastAPIApp` (unique globally)
   - **Publish**: Code
   - **Runtime stack**: Python 3.9
   - **Region**: East US (or your preference)
   - **App Service Plan**: Create new (B1 recommended)
6. Click "Review + create" → "Create"

---

## Step 4: Deploy Application

### Option A: Deploy via Git (Continuous Deployment)

#### 4.1 Configure Git Deployment
```bash
az webapp deployment user set \
  --user-name YOUR_USERNAME \
  --password YOUR_PASSWORD
```

#### 4.2 Get Git URL
```bash
az webapp deployment source config-local-git \
  --resource-group myResourceGroup \
  --name myFastAPIApp
```

Copy the Git URL (looks like: `https://your-app@myFastAPIApp.scm.azurewebsites.net/myFastAPIApp.git`)

#### 4.3 Add Remote and Push
```bash
git remote add azure <GIT_URL_FROM_ABOVE>
git push azure main
```

### Option B: Deploy via GitHub Actions (Recommended for CI/CD)

#### 4.1 Create GitHub Actions Workflow
Create file: `.github/workflows/azure-deploy.yml`

```yaml
name: Deploy to Azure

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Set up Python
      uses: actions/setup-python@v2
      with:
        python-version: '3.9'
    
    - name: Create and activate virtual environment
      run: |
        python -m venv venv
        source venv/bin/activate
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
    
    - name: Deploy to Azure
      uses: azure/webapps-deploy@v2
      with:
        app-name: 'myFastAPIApp'
        publish-profile: ${{ secrets.AZURE_PUBLISH_PROFILE }}
        package: .
```

#### 4.2 Generate Publish Profile
```bash
az webapp deployment publish-profile \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --xml > publishprofile.xml
```

#### 4.3 Add GitHub Secret
1. Go to GitHub repo → Settings → Secrets → New repository secret
2. Name: `AZURE_PUBLISH_PROFILE`
3. Value: Content of `publishprofile.xml`

#### 4.4 Push and Deploy
```bash
git add .github/
git commit -m "Add GitHub Actions workflow"
git push origin main
```

### Option C: Deploy via Azure DevOps

1. Create Azure DevOps account
2. Create new project
3. Link your Git repository
4. Create a pipeline with YAML
5. Configure automated deployments

---

## Step 5: Verify Deployment

### 5.1 Check Deployment Status
```bash
az webapp show \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --query "state"
```

### 5.2 View Application Logs
```bash
az webapp log tail \
  --resource-group myResourceGroup \
  --name myFastAPIApp
```

### 5.3 Test the App
Visit: `https://myFastAPIApp.azurewebsites.net/`

Try these endpoints:
- `https://myFastAPIApp.azurewebsites.net/` - Welcome
- `https://myFastAPIApp.azurewebsites.net/health` - Health check
- `https://myFastAPIApp.azurewebsites.net/api/info` - App info
- `https://myFastAPIApp.azurewebsites.net/api/calculate?a=10&b=5&operation=add` - Calculator
- `https://myFastAPIApp.azurewebsites.net/docs` - Swagger UI (interactive API docs)

---

## Step 6: Configuration & Environment Variables

### 6.1 Set App Settings
```bash
az webapp config appsettings set \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --settings ENVIRONMENT=production \
            DEBUG=False
```

### 6.2 View Current Settings
```bash
az webapp config appsettings list \
  --resource-group myResourceGroup \
  --name myFastAPIApp
```

### 6.3 Add Connection Strings (if needed)
```bash
az webapp config connection-string set \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --settings DefaultConnection="connection_string_here" \
  --connection-string-type SQLServer
```

---

## Step 7: Monitoring & Troubleshooting

### 7.1 Enable Application Insights
```bash
az monitor app-insights component create \
  --app myFastAPIAppInsights \
  --location eastus \
  --resource-group myResourceGroup \
  --application-type web
```

### 7.2 View Logs in Azure Portal
1. Go to Azure Portal
2. Navigate to your App Service
3. Go to "Log stream" under Monitoring
4. View real-time logs

### 7.3 Check Application Insights
1. Go to Application Insights resource
2. View performance metrics, requests, exceptions

### 7.4 Common Issues & Solutions

**Issue: Application won't start**
- Check logs: `az webapp log tail --resource-group myResourceGroup --name myFastAPIApp`
- Verify `requirements.txt` is in root directory
- Ensure Procfile is configured correctly

**Issue: 502 Bad Gateway**
- Check if port is correctly set to 8000
- Restart app: `az webapp restart --resource-group myResourceGroup --name myFastAPIApp`

**Issue: Module not found**
- Ensure all dependencies are in `requirements.txt`
- Run locally: `pip install -r requirements.txt`

---

## Step 8: Scaling & Performance

### 8.1 Scale Up (Increase Resources)
```bash
az appservice plan update \
  --name myAppServicePlan \
  --resource-group myResourceGroup \
  --sku B2
```

### 8.2 Enable Auto-scale
```bash
az monitor autoscale create \
  --resource-group myResourceGroup \
  --resource-name myAppServicePlan \
  --resource-type "Microsoft.Web/serverfarms" \
  --min-count 1 \
  --max-count 3 \
  --count 1
```

---

## Step 9: Custom Domain & SSL (Optional)

### 9.1 Add Custom Domain
```bash
az webapp config hostname add \
  --resource-group myResourceGroup \
  --webapp-name myFastAPIApp \
  --hostname yourdomain.com
```

### 9.2 Add SSL Certificate
```bash
az webapp config ssl upload \
  --resource-group myResourceGroup \
  --name myFastAPIApp \
  --certificate-file path/to/cert.pfx \
  --certificate-password your_password
```

---

## Step 10: Cleanup (When Done)

### 10.1 Delete App Service
```bash
az webapp delete \
  --resource-group myResourceGroup \
  --name myFastAPIApp
```

### 10.2 Delete Resource Group (Deletes Everything)
```bash
az group delete \
  --name myResourceGroup
```

---

## Useful Commands Reference

```bash
# Create resources
az group create --name myRG --location eastus
az appservice plan create --name myPlan --resource-group myRG --sku B1 --is-linux
az webapp create --resource-group myRG --plan myPlan --name myApp --runtime "PYTHON|3.9"

# Deployment
az webapp deployment source config-local-git --resource-group myRG --name myApp
git push azure main

# Monitoring
az webapp log tail --resource-group myRG --name myApp
az webapp show --resource-group myRG --name myApp --query "state"

# Configuration
az webapp config appsettings list --resource-group myRG --name myApp
az webapp restart --resource-group myRG --name myApp

# Cleanup
az group delete --name myRG
```

---

## Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Azure App Service Docs](https://docs.microsoft.com/en-us/azure/app-service/)
- [Azure CLI Reference](https://docs.microsoft.com/en-us/cli/azure/)
- [Gunicorn & Uvicorn Configuration](https://www.uvicorn.org/)

---

## Support

For issues or questions:
1. Check Azure App Service logs
2. Review application insights
3. Test locally with `python main.py`
4. Check [Azure Community Forums](https://docs.microsoft.com/en-us/answers/products/azure)
