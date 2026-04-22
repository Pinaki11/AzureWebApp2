@echo off
REM Azure FastAPI Deployment Script for Windows PowerShell
REM This script automates the deployment of FastAPI app to Azure

setlocal enabledelayedexpansion

echo.
echo ================================
echo Azure FastAPI Deployment Script
echo ================================
echo.

REM Check prerequisites
echo [INFO] Checking prerequisites...

where az >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Azure CLI not found. Install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli
    exit /b 1
)

where git >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Git not found. Please install Git.
    exit /b 1
)

where python >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Python not found. Please install Python 3.9+
    exit /b 1
)

echo [INFO] All prerequisites met!
echo.

REM Ask for configuration
set /p SUBSCRIPTION_ID="Enter Azure Subscription ID: "
set /p RESOURCE_GROUP="Enter Resource Group name: "
set /p APP_PLAN="Enter App Service Plan name: "
set /p APP_NAME="Enter Web App name (must be globally unique): "
set /p REGION="Enter Azure region (default: eastus): "

if "!REGION!"=="" set REGION=eastus

echo.
echo [INFO] Configuration:
echo   Subscription: !SUBSCRIPTION_ID!
echo   Resource Group: !RESOURCE_GROUP!
echo   App Service Plan: !APP_PLAN!
echo   Web App Name: !APP_NAME!
echo   Region: !REGION!
echo.

set /p CONTINUE="Continue? (y/n): "
if /I not "!CONTINUE!"=="y" (
    echo [WARNING] Deployment cancelled.
    exit /b 1
)

echo.

REM Login to Azure
echo [INFO] Logging in to Azure...
call az login
if errorlevel 1 goto error

REM Set subscription
echo [INFO] Setting subscription...
call az account set --subscription "!SUBSCRIPTION_ID!"
if errorlevel 1 goto error

REM Create resource group
echo [INFO] Creating resource group: !RESOURCE_GROUP!...
call az group create --name "!RESOURCE_GROUP!" --location "!REGION!" 2>nul || echo [WARNING] Resource group may already exist.

REM Create app service plan
echo [INFO] Creating app service plan: !APP_PLAN!...
call az appservice plan create --name "!APP_PLAN!" --resource-group "!RESOURCE_GROUP!" --sku B1 --is-linux
if errorlevel 1 goto error

REM Create web app
echo [INFO] Creating web app: !APP_NAME!...
call az webapp create --resource-group "!RESOURCE_GROUP!" --plan "!APP_PLAN!" --name "!APP_NAME!" --runtime "PYTHON|3.9"
if errorlevel 1 goto error

REM Configure app settings
echo [INFO] Configuring app settings...
call az webapp config appsettings set --resource-group "!RESOURCE_GROUP!" --name "!APP_NAME!" --settings WEBSITES_PORT=8000 SCM_DO_BUILD_DURING_DEPLOYMENT=true ENVIRONMENT=production
if errorlevel 1 goto error

REM Configure local git deployment
echo [INFO] Configuring git deployment...
call az webapp deployment source config-local-git --resource-group "!RESOURCE_GROUP!" --name "!APP_NAME!"
if errorlevel 1 goto error

REM Set deployment credentials
set /p DEPLOY_USER="Enter deployment username: "
set /p DEPLOY_PASS="Enter deployment password: "

call az webapp deployment user set --user-name "!DEPLOY_USER!" --password "!DEPLOY_PASS!"
if errorlevel 1 goto error

REM Get git URL
for /f "delims=" %%i in ('az webapp deployment source config-local-git --resource-group "!RESOURCE_GROUP!" --name "!APP_NAME!" --query url --output tsv') do set GIT_URL=%%i

echo.
echo [INFO] Deployment setup completed successfully!
echo.
echo Git URL for deployment:
echo !GIT_URL!
echo.
echo To deploy your code, run:
echo git remote add azure !GIT_URL!
echo git push azure main
echo.
echo Your app will be available at:
echo https://!APP_NAME!.azurewebsites.net
echo.

exit /b 0

:error
echo [ERROR] An error occurred during deployment!
exit /b 1
