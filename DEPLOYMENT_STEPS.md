# Azure Deployment - Quick Reference & Steps Summary

## 📋 Overview

This document provides a concise, step-by-step checklist for deploying your FastAPI application to Azure App Services.

---

## 🎯 Pre-Deployment Checklist

- [ ] Azure CLI installed
- [ ] Git installed
- [ ] Python 3.9+ installed
- [ ] Active Azure subscription
- [ ] GitHub or Azure Repos account (for CI/CD)
- [ ] All files committed to Git

---

## 🚀 Deployment Steps

### **STEP 1: Local Testing (Do This First!)**

```bash
# Create virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run locally
python main.py

# Test endpoints
# Visit: http://localhost:8000
# API docs: http://localhost:8000/docs
```

✅ **Verification**: App runs without errors, accessible at localhost:8000

---

### **STEP 2: Initialize Git Repository**

```bash
# From project directory
git init
git add .
git commit -m "Initial commit: FastAPI app ready for Azure"

# Push to GitHub (if not already done)
git remote add origin https://github.com/YOUR_USERNAME/AzureWebApp.git
git branch -M main
git push -u origin main
```

✅ **Verification**: Code is pushed to GitHub/Azure Repos

---

### **STEP 3: Create Azure Resources**

#### **Option A: Using CLI (Fastest)**

```bash
# Login to Azure
az login

# Define variables (customize these)
SET RESOURCE_GROUP=myResourceGroup
SET APP_PLAN=myAppServicePlan
SET APP_NAME=myFastAPIApp
SET REGION=eastus

# Create resource group
az group create --name myResourceGroup --location eastus

# Create App Service Plan
az appservice plan create ^
  --name myAppServicePlan ^
  --resource-group myResourceGroup ^
  --sku B1 ^
  --is-linux

# Create Web App
az webapp create ^
  --resource-group myResourceGroup ^
  --plan myAppServicePlan ^
  --name myFastAPIApp ^
  --runtime "PYTHON|3.9"
```

**SKU Options:**
- `F1`: Free (limited, development only)
- `B1`: Basic, ~$50/month (recommended)
- `B2`: Basic, ~$100/month
- `S1`: Standard, ~$100/month

#### **Option B: Using Azure Portal**

1. Visit: https://portal.azure.com/
2. Click "Create a resource"
3. Search for "App Service" → Click "Create"
4. Fill in details:
   - Resource Group: Create new
   - Name: `myFastAPIApp` (globally unique)
   - Runtime: Python 3.9
   - Region: East US
5. Click "Create"

✅ **Verification**: App Service created and visible in Azure Portal

---

### **STEP 4: Configure Azure App**

```bash
# Set environment variables
az webapp config appsettings set ^
  --resource-group myResourceGroup ^
  --name myFastAPIApp ^
  --settings WEBSITES_PORT=8000 ^
            SCM_DO_BUILD_DURING_DEPLOYMENT=true ^
            ENVIRONMENT=production
```

✅ **Verification**: Settings visible in Azure Portal → App Service → Configuration

---

### **STEP 5: Deploy Your Code**

#### **Option A: Git Push (Simple)**

```bash
# Configure local Git deployment
az webapp deployment source config-local-git ^
  --resource-group myResourceGroup ^
  --name myFastAPIApp

# Save the Git URL shown (looks like https://...@....scm.azurewebsites.net/...)

# Add Azure as remote
git remote add azure [GIT_URL_FROM_ABOVE]

# Deploy by pushing
git push azure main
```

#### **Option B: GitHub Actions (Recommended for CI/CD)**

1. Create `.github/workflows/azure-deploy.yml`:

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
    
    - name: Deploy to Azure
      uses: azure/webapps-deploy@v2
      with:
        app-name: 'myFastAPIApp'
        publish-profile: ${{ secrets.AZURE_PUBLISH_PROFILE }}
        package: .
```

2. Get publish profile:

```bash
az webapp deployment publish-profile ^
  --resource-group myResourceGroup ^
  --name myFastAPIApp --xml > publishprofile.xml
```

3. Add to GitHub Secrets:
   - Go to GitHub → Settings → Secrets → New repository secret
   - Name: `AZURE_PUBLISH_PROFILE`
   - Value: Content of `publishprofile.xml`

4. Push code:

```bash
git add .github/
git commit -m "Add GitHub Actions workflow"
git push origin main
```

✅ **Verification**: Check deployment status in Azure Portal → App Service → Deployment slots

---

### **STEP 6: Verify Deployment**

```bash
# Check app status
az webapp show ^
  --resource-group myResourceGroup ^
  --name myFastAPIApp ^
  --query "state"

# View live logs
az webapp log tail ^
  --resource-group myResourceGroup ^
  --name myFastAPIApp
```

✅ **Verification**: App status is "Running"

---

### **STEP 7: Test Your Application**

Visit these URLs to verify:

- **Welcome Page**: `https://myFastAPIApp.azurewebsites.net/`
- **Health Check**: `https://myFastAPIApp.azurewebsites.net/health`
- **API Info**: `https://myFastAPIApp.azurewebsites.net/api/info`
- **Swagger UI**: `https://myFastAPIApp.azurewebsites.net/docs`
- **Calculator**: `https://myFastAPIApp.azurewebsites.net/api/calculate?a=10&b=5&operation=add`

✅ **Verification**: All endpoints return expected responses

---

## 🔄 Update & Redeploy

After making changes to your code:

```bash
# Commit changes
git add .
git commit -m "Update: describe your changes"

# Deploy (automatically with GitHub Actions or manual push)
git push azure main      # If using Git deployment
# OR
git push origin main     # If using GitHub Actions
```

---

## 📊 Monitoring & Logs

### View Live Logs
```bash
az webapp log tail --resource-group myResourceGroup --name myFastAPIApp
```

### View in Azure Portal
1. Go to Azure Portal
2. Navigate to your App Service
3. Select "Monitoring" → "Log stream"

### Enable Application Insights
```bash
az monitor app-insights component create ^
  --app myFastAPIAppInsights ^
  --location eastus ^
  --resource-group myResourceGroup ^
  --application-type web
```

---

## 🛠️ Troubleshooting

### Problem: App won't start

**Solution:**
```bash
# Check logs
az webapp log tail --resource-group myResourceGroup --name myFastAPIApp

# Check requirements.txt is in root
# Verify Python version compatibility
# Restart app
az webapp restart --resource-group myResourceGroup --name myFastAPIApp
```

### Problem: 502 Bad Gateway

**Solution:**
```bash
# Verify port is set correctly
az webapp config appsettings set --resource-group myResourceGroup --name myFastAPIApp --settings WEBSITES_PORT=8000

# Restart
az webapp restart --resource-group myResourceGroup --name myFastAPIApp
```

### Problem: Module not found

**Solution:**
```bash
# Ensure all packages in requirements.txt
pip list > requirements.txt  # Update requirements

# Commit and push
git add requirements.txt
git commit -m "Update requirements"
git push azure main
```

---

## 💰 Cost Estimation

| Tier | Monthly Cost | Use Case |
|------|-------------|----------|
| F1 (Free) | $0 | Development/Testing only |
| B1 (Basic) | ~$50 | Small production apps |
| B2 (Basic) | ~$100 | Medium production apps |
| S1 (Standard) | ~$100 | High-traffic apps |

---

## 🗑️ Cleanup (Delete Resources)

When you're done and want to stop incurring costs:

```bash
# Delete Web App
az webapp delete --resource-group myResourceGroup --name myFastAPIApp

# Delete App Service Plan
az appservice plan delete --resource-group myResourceGroup --name myAppServicePlan

# Delete entire Resource Group (deletes everything)
az group delete --name myResourceGroup
```

⚠️ **Warning**: This cannot be undone!

---

## 📚 Useful Commands Quick Reference

```bash
# List all apps
az webapp list --query "[].{name:name, status:state}"

# Get app URL
az webapp show --resource-group myResourceGroup --name myFastAPIApp --query defaultHostName

# Restart app
az webapp restart --resource-group myResourceGroup --name myFastAPIApp

# Scale up resources
az appservice plan update --name myAppServicePlan --resource-group myResourceGroup --sku B2

# View config
az webapp config appsettings list --resource-group myResourceGroup --name myFastAPIApp
```

---

## 🎓 Learning Resources

- [FastAPI Official Docs](https://fastapi.tiangolo.com/)
- [Azure App Service Python Guide](https://docs.microsoft.com/en-us/azure/app-service/quickstart-python)
- [Azure CLI Reference](https://docs.microsoft.com/en-us/cli/azure/reference-index)
- [Gunicorn & Uvicorn](https://www.uvicorn.org/)
- [GitHub Actions for Azure](https://github.com/Azure/webapps-deploy)

---

## ✅ Success Checklist

- [ ] App runs locally without errors
- [ ] Code committed to Git
- [ ] Azure Resources created
- [ ] Code deployed successfully
- [ ] App accessible at `https://myFastAPIApp.azurewebsites.net/`
- [ ] Health check returns `{"status": "healthy"}`
- [ ] Swagger UI accessible at `/docs`
- [ ] Logs visible in Azure Portal

---

## 🆘 Need Help?

1. **Check Logs**: `az webapp log tail --resource-group myResourceGroup --name myFastAPIApp`
2. **Verify Locally**: Run `python main.py` locally first
3. **Check Requirements**: Ensure all dependencies are in `requirements.txt`
4. **Azure Support**: Visit https://docs.microsoft.com/en-us/azure/ for detailed docs
5. **FastAPI Support**: Visit https://fastapi.tiangolo.com/ for framework-specific help

---

**You're all set! Your FastAPI app is now live on Azure! 🎉**
